import { readBackup } from './core/backup';
import type { GuestProfile, Round } from './core/progress';
import { guestSession, saveRound, exportBackup, restoreBackup } from './profile';

const el = (id: string) => document.getElementById(id)!;
const dialog = el('backupDialog') as HTMLDialogElement;
const open = el('backups') as HTMLButtonElement;
const input = el('backupFile') as HTMLInputElement;
const message = el('backupMessage');
const label = el('guest');
let owner = '';
let hasRounds = false;
let busy = false;

function show(profile: GuestProfile, status: string) {
  owner = profile.id;
  hasRounds = !!profile.rounds;
  label.textContent =
    'Invitado #' +
    owner.slice(0, 6).toUpperCase() +
    ' · ' +
    status +
    ' · ' +
    profile.plumes +
    ' plumas';
  el('backupStats').textContent = profile.rounds + ' partidas · ' + profile.plumes + ' plumas';
}

let pending = guestSession().then(({ profile, local, recovered }) => {
  if (!local) {
    label.textContent = 'Invitado temporal · Sin guardado';
    return;
  }
  show(profile, recovered ? 'Perfil recuperado' : 'Local');
  open.disabled = false;
});

export function recordResult(round: Round) {
  if (owner) label.textContent = 'Guardando partida…';
  open.disabled = true;
  pending = pending.then(async () => {
    if (!owner) return;
    try {
      show(await saveRound(owner, round), 'Guardado local');
    } catch {
      label.textContent = 'Partida sin guardar · Revisa el almacenamiento';
    } finally {
      open.disabled = false;
    }
  });
}

export function managingProgress() {
  return dialog.open || busy;
}

open.onclick = () => {
  message.textContent = '';
  dialog.showModal();
};
el('closeBackup').onclick = () => dialog.close();
dialog.oncancel = e => {
  if (busy) e.preventDefault();
};

async function run(task: () => Promise<string>) {
  if (busy) return;
  busy = true;
  message.textContent = 'Procesando…';
  const buttons = dialog.querySelectorAll('button');
  buttons.forEach(b => (b.disabled = true));
  try {
    message.textContent = await task();
  } catch {
    message.textContent = 'No se pudo completar. Tu progreso sigue intacto.';
  } finally {
    busy = false;
    buttons.forEach(b => (b.disabled = false));
  }
}

el('exportBackup').onclick = () =>
  run(async () => {
    const data = await exportBackup(owner);
    const link = document.createElement('a');
    link.download = 'Eggbound-' + owner.slice(0, 6) + '.json';
    link.href = URL.createObjectURL(new Blob([JSON.stringify(data)], { type: 'application/json' }));
    link.click();
    setTimeout(() => URL.revokeObjectURL(link.href), 30000);
    return 'Copia preparada. Revisa tus descargas.';
  });

el('importBackup').onclick = () => input.click();
input.onchange = () => {
  const file = input.files?.[0];
  input.value = '';
  if (!file) return;
  void run(async () => {
    let data;
    try {
      data = readBackup(JSON.parse(await file.text()));
    } catch {
      return 'Archivo dañado o incompatible. No se cambió tu progreso.';
    }
    if (data.profile.id !== owner && hasRounds)
      return 'Esta copia es de otro invitado. Usa un perfil vacío para restaurarla.';
    if (
      data.profile.id !== owner &&
      !confirm(
        '¿Restaurar el invitado #' +
          data.profile.id.slice(0, 6).toUpperCase() +
          '? Solo se permite en un perfil vacío.'
      )
    )
      return 'Importación cancelada.';
    const result = await restoreBackup(owner, data);
    show(result.profile, 'Guardado local');
    return result.count
      ? 'Partidas recuperadas: ' + result.count
      : 'Perfil al día. Sin partidas nuevas.';
  });
};
