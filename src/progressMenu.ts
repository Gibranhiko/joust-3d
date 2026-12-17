import { collection } from './core/adventure';
import type { GuestProfile, Adventure } from './core/progress';
import { guestSession, saveRound, exportBackup, restoreBackup } from './profile';

const label = document.getElementById('saveStatus')!;
let owner = '';
export let discovered = 0;
export let hasPlayed = false;
let timer = 0;
let devBusy = () => false;
function notify(text: string, error = false) {
  clearTimeout(timer);
  label.hidden = false;
  label.textContent = text;
  label.toggleAttribute('data-error', error);
  if (!error) timer = window.setTimeout(() => (label.hidden = true), 2300);
}
function show(profile: GuestProfile) {
  owner = profile.id;
  discovered = profile.discoveries ?? 0;
  hasPlayed = !!(profile.rounds || profile.xp || profile.plumes);
  document.getElementById('collection')!.textContent = collection(discovered);
  document.getElementById('xp')!.textContent = String(profile.xp ?? 0);
  document.getElementById('plumes')!.textContent = String(profile.plumes ?? 0);
}
let pending = guestSession().then(({ profile, local, recovered }) => {
  if (!local) {
    document.getElementById('savePrompt')!.textContent =
      'Estás jugando sin guardado. Al salir perderás el progreso de esta aventura.';
    notify('Puedes jugar, pero tu progreso no se guardará en este navegador.', true);
    return;
  }
  show(profile);
  if (import.meta.env.DEV && new URLSearchParams(location.search).has('dev-saves')) {
    void import('./devBackups').then(m => (devBusy = m.setup(owner)));
  }
  if (recovered) notify('Recuperamos tu progreso');
});
export function recordResult(round: Adventure) {
  const task = pending.then(async () => {
    if (!owner) return 'temporary' as const;
    if (round.closed) notify('Guardando…');
    try {
      show(await saveRound(owner, round));
      document.getElementById('savePrompt')!.textContent =
        'Tu aventura termina aquí. Conservas las plumas y la experiencia que ganaste.';
      if (round.closed || label.hasAttribute('data-error')) notify('Progreso guardado');
      return 'saved' as const;
    } catch {
      notify('No pudimos guardar. Vuelve a intentarlo desde pausa.', true);
      return 'failed' as const;
    }
  });
  pending = task.then(() => {});
  return task;
}
export function managingProgress() {
  return devBusy();
}

export async function shareProgress() {
  await pending;
  if (!owner) throw Error('Storage unavailable');
  return exportBackup(owner);
}
export async function receiveProgress(data: Awaited<ReturnType<typeof exportBackup>>) {
  const { profile } = await restoreBackup(owner, data);
  show(profile);
}
