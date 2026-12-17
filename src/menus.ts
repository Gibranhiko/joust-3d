import { sound, wake } from './sound';
import { points } from './core/balance';

type Root = 'home' | 'pause' | 'end';
type Page = Root | 'settings' | 'help' | 'confirm' | 'style' | 'rooms' | 'pair';
const el = (id: string) => document.getElementById(id)!;
for (const id of ['music', 'effects', 'rumble', 'autoCamera', 'guidance']) {
  const input = el(id) as HTMLInputElement;
  try {
    const saved = localStorage.getItem('egg-' + id);
    if (saved !== null) {
      if (input.type === 'checkbox') input.checked = saved === 'true';
      else input.value = saved;
    }
  } catch {
    /* Optional platform feature unavailable. */
  }
  input.oninput = () => {
    try {
      localStorage.setItem(
        'egg-' + id,
        input.type === 'checkbox' ? String(input.checked) : input.value
      );
    } catch {
      /* Optional platform feature unavailable. */
    }
  };
}

const cover = el('cover');
const screens = Array.from(cover.querySelectorAll<HTMLElement>('[data-screen]'));
const instructions = [
  ['Moverte', 'WASD', 'Palanca izquierda'],
  ['Girar cámara', 'Ratón o Q / E', 'Palanca derecha'],
  ['Centrar cámara', 'C', 'R3'],
  ['Aletear o saltar', 'Espacio', 'A · RT para subir'],
  ['Correr en tierra', 'Shift', 'RB'],
  ['Caer en picada', 'Shift', 'B o LT'],
  ['Usar poder', 'F', 'X'],
  ['Gesto en tierra', 'G', 'Y'],
  ['Clasificación', 'Tab', 'View'],
  ['Pausa', 'P o Esc', 'Start'],
];
export function createMenus(actions: {
  play: () => void;
  finish: (summary: boolean) => void;
  exit: () => void;
}) {
  let root: Root = 'home',
    page: Page = 'home',
    returnFocus: HTMLElement | undefined;
  let accept = actions.exit;
  let lastAxis = 0,
    repeatAt = 0;
  let pad = false;
  const controls = () =>
    Array.from(
      cover.querySelectorAll<HTMLElement>('[data-screen]:not([hidden]) :is(button,input)')
    ).filter(b => !b.closest('[hidden]'));
  function device(gamepad: boolean) {
    pad = gamepad;
    cover.classList.toggle('pad', pad);
    el('controller').textContent = pad
      ? '✚  Mover     A  Elegir     B  Volver'
      : '↑ ↓  Mover     Enter  Elegir';
    el('controls').innerHTML = instructions
      .map(
        ([label, keys, buttons]) =>
          '<div>' + label + '<strong>' + (pad ? buttons : keys) + '</strong></div>'
      )
      .join('');
  }
  device(false);
  el('objective').textContent =
    `Explora sin límite de tiempo. Termina desde pausa para ver quién lleva la corona. Cae sobre tus rivales y atrapa sus huevos para robar poderes. Busca plumas (+${points.plume}) y cristales (+${points.crystal}).`;
  function show(next: Page, focus?: HTMLElement) {
    page = next;
    cover.hidden = false;
    cover.dataset.page = page;
    document.body.classList.toggle('results', page === 'end');
    for (const screen of screens) {
      screen.hidden = screen.dataset.screen !== page;
      if (!screen.hidden) screen.scrollTop = 0;
    }
    const target = focus ?? controls()[0];
    target?.focus({ preventScroll: true });
    if (target && target.getBoundingClientRect().bottom > innerHeight)
      target.scrollIntoView({ block: 'nearest' });
  }
  function back() {
    if (page !== root) show(root, returnFocus);
    else if (page === 'pause') actions.play();
    else if (page === 'end') actions.exit();
  }
  for (const b of cover.querySelectorAll<HTMLButtonElement>('[data-open]')) {
    b.onclick = () => {
      returnFocus = b;
      show(b.dataset.open as Page);
    };
  }
  for (const b of cover.querySelectorAll<HTMLButtonElement>('[data-back]')) b.onclick = back;
  function confirm(finish: boolean) {
    returnFocus = el(finish ? 'finish' : 'exit');
    el('question').textContent = finish ? '¿Terminar la aventura?' : '¿Salir al menú?';
    el('accept').textContent = finish ? 'Ver resultados' : 'Salir';
    accept = () => actions.finish(finish);
    show('confirm');
  }
  el('accept').onclick = () => accept();
  el('exit').onclick = () => confirm(false);
  el('finish').onclick = () => confirm(true);
  el('alternate').onclick = actions.exit;
  for (const id of ['play', 'resume', 'again']) el(id).onclick = actions.play;
  for (const input of cover.querySelectorAll<HTMLInputElement>('input[type=range]')) {
    const update = () => {
      input.nextElementSibling!.textContent =
        input.id === 'guidance'
          ? ['Sin ayuda', 'Suave', 'Intensa'][input.valueAsNumber]
          : input.value + '%';
    };
    input.addEventListener('input', update);
    update();
  }
  cover.addEventListener(
    'click',
    e => {
      if ((e.target as HTMLElement).closest('button')) sound('select');
    },
    true
  );
  cover.addEventListener('pointermove', e => {
    if (!e.movementX && !e.movementY) return;
    if (pad) device(false);
    const b = (e.target as HTMLElement).closest('button');
    if (b && b !== document.activeElement) {
      b.focus({ preventScroll: true });
      sound('navigate');
    }
  });
  function move(direction: number) {
    const all = controls();
    const index = all.indexOf(document.activeElement as HTMLElement);
    if (
      page === 'rooms' &&
      all[index]?.parentElement?.id === 'keypad' &&
      Math.abs(direction) === 2
    ) {
      all[index + Math.sign(direction)]?.focus();
      return;
    }
    if (page === 'end') direction = Math.sign(direction);
    if (Math.abs(direction) === 2) {
      const field = all[index];
      if (field instanceof HTMLInputElement) {
        if (field.type === 'range') {
          field.value = String(
            field.valueAsNumber + Math.sign(direction) * (field.id === 'guidance' ? 1 : 5)
          );
          field.dispatchEvent(new Event('input'));
        } else if (field.type === 'checkbox' && field.checked !== direction > 0) field.click();
        sound('navigate');
      }
      return;
    }
    const next = all[(index + direction + all.length) % all.length];
    next?.focus();
    sound('navigate');
  }
  function activate() {
    const active = controls().find(c => c === document.activeElement) ?? controls()[0];
    if (active instanceof HTMLInputElement && active.type === 'range') move(1);
    else active?.click();
  }
  return {
    display(next: Root) {
      root = next;
      show(next);
    },
    hide() {
      cover.hidden = true;
      document.body.classList.remove('results');
    },
    device,
    key(e: KeyboardEvent) {
      if (page === 'pair' && document.activeElement?.id === 'pairCode') {
        if (e.code === 'Backspace') return;
        if (e.code === 'Enter') {
          el('connect').click();
          return;
        }
      }
      if (pad) device(false);
      const dir = (
        { ArrowUp: -1, ArrowDown: 1, ArrowLeft: -2, ArrowRight: 2 } as Record<string, number>
      )[e.code];
      if (dir) move(dir);
      else if (e.code === 'Enter' || e.code === 'Space') {
        if (!e.repeat) activate();
      } else if (
        e.code === 'Escape' ||
        e.code === 'Backspace' ||
        (page === 'pause' && e.code === 'KeyP')
      ) {
        if (!e.repeat) back();
      } else if (page === 'pause' && e.code === 'KeyR') confirm(true);
      else return;
      e.preventDefault();
    },
    gamepad(x: number, y: number, now: number, pressed: number) {
      const axis =
        now & 4096
          ? -1
          : now & 8192
            ? 1
            : now & 16384
              ? -2
              : now & 32768
                ? 2
                : Math.abs(x) > Math.abs(y) && Math.abs(x) > 0.55
                  ? Math.sign(x) * 2
                  : Math.abs(y) > 0.55
                    ? Math.sign(y)
                    : 0;
      if ((axis || pressed) && !pad) device(true);
      if (pressed || (axis !== lastAxis && axis)) wake();
      const t = performance.now();
      if (axis && (axis !== lastAxis || t > repeatAt)) {
        move(axis);
        repeatAt = t + (axis !== lastAxis ? 400 : 140);
      }
      lastAxis = axis;
      if (pressed & 2) back();
      else if (pressed & 8 && page === 'pause') confirm(true);
      else if (pressed & 512 && page === 'pause') actions.play();
      else if (pressed & 513) activate();
    },
  };
}
