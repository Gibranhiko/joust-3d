import { readBackup } from './core/backup';
import { shareProgress, receiveProgress } from './progressMenu';

export function pairing(
  post: (
    path: string,
    data: object
  ) => Promise<{
    error?: string;
    token?: string;
    code?: string;
    check?: string;
    confirmed?: boolean;
    upload?: boolean;
    save?: unknown;
    creator?: boolean;
  }>
) {
  const el = (id: string) => document.getElementById(id)!;
  const message = el('pairText'),
    number = el('pairNumber'),
    confirm = el('approvePair'),
    start = el('pairStart'),
    code = el('pairCode') as HTMLInputElement;
  el('linkProfile').hidden = false;
  let generation = 0,
    token = '',
    timer = 0;
  function reset() {
    generation++;
    clearTimeout(timer);
    if (token) void post('pair', { action: 'cancel', token }).catch(() => {});
    token = code.value = message.textContent = number.textContent = '';
    start.hidden = false;
    confirm.hidden = true;
  }
  const observer = new MutationObserver(() => {
    if (el('cover').dataset.page !== 'pair') reset();
  });
  observer.observe(el('cover'), { attributes: true, attributeFilter: ['data-page'] });
  function finish(text: string) {
    token = '';
    reset();
    message.textContent = text;
    el('pairBack').focus();
  }
  async function send(action: string, extra: object = {}) {
    const id = ++generation;
    clearTimeout(timer);
    start.hidden = confirm.hidden = true;
    if (action === 'new' || action === 'link') message.textContent = 'Conectando…';
    try {
      const data = await post('pair', { action, token, ...extra });
      if (id !== generation) return;
      if (data.error) {
        finish(data.error);
        return;
      }
      if (data.token) {
        token = data.token;
        number.textContent = data.code ?? '';
        message.textContent = 'Código válido por dos minutos. Esperando al otro equipo…';
      }
      if (data.check && !data.confirmed) {
        number.textContent = data.check;
        message.textContent =
          'Comprueba que estas cuatro cifras coinciden en ambos equipos antes de compartir tu progreso.';
        confirm.hidden = false;
        confirm.focus();
        return;
      }
      if (data.confirmed) {
        number.textContent = '';
        message.textContent = 'Esperando confirmación del otro equipo…';
      }
      if (data.upload) {
        message.textContent = 'Sincronizando…';
        number.textContent = '';
        const save = await shareProgress();
        if (id === generation) void send('share', { save });
        return;
      }
      if (data.save) {
        const incoming = readBackup(data.save);
        const local = await shareProgress();
        if (id !== generation) return;
        if (
          local.profile.id !== incoming.profile.id &&
          local.rounds.length &&
          incoming.rounds.length
        ) {
          finish('Son dos partidas de perfiles distintos. Cada equipo conserva su progreso.');
          return;
        }
        if (incoming.rounds.length || (!data.creator && !local.rounds.length))
          await receiveProgress(incoming);
        if (id !== generation) return;
        void post('pair', { action: 'done', token }).catch(() => {});
        finish('Progreso actualizado en este equipo.');
        return;
      }
      timer = window.setTimeout(() => void send('status'), 500);
    } catch {
      if (id !== generation) return;
      reset();
      message.textContent = 'No se pudo sincronizar. Conservaste tu progreso local.';
      el('pairBack').focus();
    }
  }
  confirm.onclick = () => void send('yes', { check: number.textContent });
  el('offer').onclick = () => void send('new');
  el('connect').onclick = () => {
    if (!/^\d{6}$/.test(code.value)) {
      message.textContent = 'Escribe las seis cifras.';
      code.focus();
      return;
    }
    void send('link', { code: code.value });
  };
}
