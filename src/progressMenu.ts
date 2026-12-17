import type { GuestProfile, Round } from './core/progress';
import { guestSession, saveRound } from './profile';

const label = document.getElementById('saveStatus')!;
let owner = '';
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
  document.getElementById('plumes')!.textContent = String(profile.plumes ?? 0);
}
let pending = guestSession().then(({ profile, local, recovered }) => {
  if (!local) {
    notify('Puedes jugar, pero tu progreso no se guardará en este navegador.', true);
    return;
  }
  show(profile);
  if (import.meta.env.DEV && new URLSearchParams(location.search).has('dev-saves')) {
    void import('./devBackups').then(m => (devBusy = m.setup(owner)));
  }
  if (recovered) notify('Recuperamos tu progreso');
});
export function recordResult(round: Round) {
  pending = pending.then(async () => {
    if (!owner) return;
    notify('Guardando…');
    try {
      show(await saveRound(owner, round));
      notify('Progreso guardado');
    } catch {
      notify('Esta partida no se guardó. Revisa el espacio disponible.', true);
    }
  });
}
export function managingProgress() {
  return devBusy();
}
