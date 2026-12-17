import { readBackup } from './core/backup';
import { exportBackup, restoreBackup } from './profile';
export function setup(owner: string) {
  document.body.insertAdjacentHTML(
    'beforeend',
    `<button id="backups" style="position:fixed;bottom:5px;left:5px;z-index:6">Respaldo</button><dialog id="backupDialog" aria-labelledby="backupTitle">
      <h2 id="backupTitle">Mi progreso</h2>
      <p><b id="backupStats"></b></p>
      <p>Tu progreso vive en este navegador. Guarda una copia antes de cambiar de equipo o borrar los datos del sitio.</p>
      <button id="exportBackup">Descargar copia</button>
      <button id="importBackup">Importar copia</button>
      <input id="backupFile" type="file" accept=".json,application/json" hidden />
      <p>Se agregan solo partidas nuevas. Para cambiar de invitado necesitas un perfil vacío.</p>
      <div id="backupMessage" role="status"></div>
      <button id="closeBackup">Volver</button>
    </dialog><style>      #backups, #closeBackup {
        width: auto;
        padding: 5px 10px;
        font-size: 12px;
        color: #92fbd9;
        background: #245069;
        box-shadow: none;
      }
      #backups:disabled { display: none; }
      #backupDialog {
        margin: auto;
        width: min(430px, 94vw);
        background: #101c3d;
        border: 1px solid #86ecff88;
        border-radius: 22px;
        padding: 24px;
        color: white;
        text-align: center;
      }
      #backupDialog::backdrop { background: #06132ccc; }
      #backupDialog h2 { color: #ffdc54; }
      #backupDialog p { margin: 12px 0; font-size: 14px; }
      #backupDialog button { margin: 6px 0; font-size: 15px; }
      #backupDialog button:disabled { opacity: 0.6; }
      #backupMessage { min-height: 1.6em; color: #86ecff; }
</style>`
  );
  const el = (id: string) => document.getElementById(id)!;
  const dialog = el('backupDialog') as HTMLDialogElement;
  const open = el('backups') as HTMLButtonElement;
  const input = el('backupFile') as HTMLInputElement;
  const message = el('backupMessage');

  let busy = false;
  let hasRounds = false;
  open.onclick = async () => {
    const { profile } = await exportBackup(owner);
    hasRounds = profile.rounds > 0 || !!profile.xp || !!profile.discoveries;
    el('backupStats').textContent = profile.rounds + ' partidas · ' + profile.plumes + ' plumas';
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
      link.href = URL.createObjectURL(
        new Blob([JSON.stringify(data)], { type: 'application/json' })
      );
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
      await restoreBackup(owner, data);
      location.reload();
      return 'Progreso restaurado';
    });
  };

  return () => dialog.open || busy;
}
