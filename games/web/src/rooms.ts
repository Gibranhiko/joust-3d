import { pairing } from './pair';
import type { Controls, RoomFrame } from './core/room';
type Session = { code: string; i: number; token: string; frame: RoomFrame };
const el = (id: string) => document.getElementById(id)!;
async function post(path: string, data: object) {
  const response = await fetch('/' + path, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(data),
    signal: AbortSignal.timeout(2500),
    keepalive: path === 'leave',
  });
  if (!response.ok) throw Error();
  return response.json();
}
export function rooms(begin: () => void, lost: () => void) {
  const enabled = document.documentElement.hasAttribute('data-rooms');
  if (enabled) pairing(post);
  el('openRoom').hidden = !enabled;
  const code = el('digits');
  const message = el('roomMessage');
  let session: Session | undefined,
    seq = 0,
    requesting = false,
    last = 0,
    joining = false,
    failures = 0;
  function digit(d: string) {
    code.textContent =
      d === 'back' ? code.textContent!.slice(0, -1) : (code.textContent + d).slice(0, 6);
    message.textContent = '';
  }
  const panel = el('keypad');
  for (const d of '1234567890') {
    const b = document.createElement('button');
    b.textContent = d;
    b.onclick = () => digit(d);
    panel.append(b);
  }
  el('erase').onclick = () => digit('back');
  async function enter(value: string | null) {
    if (joining || session || !enabled) return;
    if (value !== null && value.length !== 6) {
      message.textContent = 'Faltan cifras del código';
      return;
    }
    joining = true;
    message.textContent = 'Conectando…';
    try {
      const data = await post('join', { code: value });
      if (data.error) {
        message.textContent = data.error;
        return;
      }
      if (el('cover').dataset.page !== 'rooms' || el('cover').hidden) {
        void post('leave', { token: data.token }).catch(() => {});
        return;
      }
      session = data;
      seq = last = failures = 0;
      requesting = false;
      code.textContent = message.textContent = '';
      begin();
    } catch {
      message.textContent = 'No se pudo conectar al servidor local';
    } finally {
      joining = false;
    }
  }
  el('createRoom').onclick = () => void enter(null);
  el('joinRoom').onclick = () => void enter(code.textContent!);
  function leave() {
    const prior = session;
    session = undefined;
    if (prior) void post('leave', { token: prior.token }).catch(() => {});
  }
  window.addEventListener('pagehide', e => {
    if (session) {
      leave();
      if (e.persisted) lost();
    }
  });
  return {
    get current() {
      return session;
    },
    leave,
    type(key: string) {
      if (el('cover').dataset.page !== 'rooms') return false;
      if (/^\d$/.test(key)) {
        digit(key);
        if (code.textContent?.length === 6) el('joinRoom').focus();
      } else if (key === 'Backspace') digit('back');
      else return false;
      return true;
    },
    send(now: number, playing: boolean, controls: () => Controls) {
      const member = session;
      if (!member || requesting || now - last < (playing ? 30 : 500)) return;
      requesting = true;
      last = now;
      const input = playing ? controls() : { x: 0, z: 0 };
      post('play', { ...input, token: member.token, seq: ++seq })
        .then(data => {
          if (session !== member) return;
          if (data.error) {
            session = undefined;
            lost();
            return;
          }
          failures = 0;
          member.frame = data;
        })
        .catch(() => {
          if (session === member && ++failures >= 3) {
            leave();
            lost();
          }
        })
        .finally(() => {
          if (member === session) requesting = false;
        });
    },
  };
}
