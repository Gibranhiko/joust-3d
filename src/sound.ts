import song from './feathers.mp3?url';
let ctx: AudioContext,
  fx: GainNode,
  music: GainNode,
  filter: BiquadFilterNode,
  noise: AudioBuffer,
  wind: GainNode,
  falls: GainNode;
const slider = (id: string) => document.getElementById(id) as HTMLInputElement;
const vol = (id: string) => Number(slider(id).value) / 100;
for (const id of ['music', 'effects', 'rumble']) {
  const input = slider(id);
  try {
    const saved = localStorage.getItem('egg-' + id);
    if (saved !== null) {
      if (id === 'rumble') input.checked = saved === 'true';
      else input.value = saved;
    }
  } catch {
    /* Optional platform feature unavailable. */
  }
  input.oninput = () => {
    try {
      localStorage.setItem('egg-' + id, id === 'rumble' ? String(input.checked) : input.value);
    } catch {
      /* Optional platform feature unavailable. */
    }
  };
}
export function wake() {
  if (!ctx) {
    ctx = new AudioContext();
    fx = ctx.createGain();
    music = ctx.createGain();
    filter = ctx.createBiquadFilter();
    const limiter = ctx.createDynamicsCompressor();
    limiter.connect(ctx.destination);
    fx.connect(limiter);
    music.connect(filter).connect(limiter);
    music.gain.value = 0;
    fx.gain.value = vol('effects');
    noise = ctx.createBuffer(1, ctx.sampleRate * 2, ctx.sampleRate);
    const data = noise.getChannelData(0);
    for (let i = 0; i < data.length; i++) data[i] = Math.random() * 2 - 1;
    const air = ctx.createBufferSource(),
      low = ctx.createBiquadFilter();
    air.buffer = noise;
    air.loop = true;
    wind = ctx.createGain();
    wind.gain.value = 0;
    low.frequency.value = 760;
    air.connect(low).connect(wind).connect(fx);
    falls = ctx.createGain();
    falls.gain.value = 0;
    const rush = ctx.createBiquadFilter();
    rush.frequency.value = 1700;
    air.connect(rush).connect(falls).connect(fx);
    air.start();
    const track = new Audio(song);
    track.loop = true;
    ctx.createMediaElementSource(track).connect(music);
    player = track;
  }
  if (ctx.state === 'suspended') void ctx.resume();
  if (player.paused) void player.play().catch(() => {});
}
let player: HTMLAudioElement;
let pulse = -1;
export function mix(
  play: boolean,
  slow: boolean,
  speed: number,
  last: boolean,
  tempo: number,
  water: number
) {
  if (!ctx) return;
  const t = ctx.currentTime;
  fx.gain.setTargetAtTime(vol('effects'), t, 0.04);
  music.gain.setTargetAtTime(vol('music') * (play ? (slow ? 0.17 : 0.63) : 0.23), t, 0.055);
  filter.frequency.setTargetAtTime(play && !slow ? 15000 : 920, t, 0.045);
  falls.gain.setTargetAtTime(play ? 0.25 * water : 0, t, 0.18);
  wind.gain.setTargetAtTime(play ? Math.min(0.29, speed * 0.006) : 0, t, 0.09);

  const target = play ? tempo : 1;
  const diff = target - player.playbackRate;
  if (Math.abs(diff) > 0.0001) {
    player.preservesPitch = true;
    player.playbackRate = Math.abs(diff) < 0.012 ? target : player.playbackRate + 0.27 * diff;
  }
  const beat = Math.floor((player.currentTime * 92) / 30);
  if (beat !== pulse && (last || tempo > 1) && play) hiss(5300, 2400, 0.073, 0.075);
  pulse = beat;
}
export function rumble(strong = false) {
  if (!slider('rumble').checked) return;
  const motor = Array.from(navigator.getGamepads?.() ?? []).find(
    p => p?.connected
  )?.vibrationActuator;
  try {
    void motor
      ?.playEffect?.('dual-rumble', {
        duration: strong ? 115 : 44,
        strongMagnitude: strong ? 0.58 : 0.06,
        weakMagnitude: strong ? 0.65 : 0.2,
        startDelay: 0,
      })
      .catch(() => {});
  } catch {
    /* Optional platform feature unavailable. */
  }
}
function wave(freq: number, end: number, d: number, v: number, delay = 0, air = false) {
  if (!ctx) return;
  const t = ctx.currentTime + delay,
    g = ctx.createGain();
  g.gain.setValueAtTime(0, t);
  g.gain.linearRampToValueAtTime(v, t + 0.009);
  g.gain.exponentialRampToValueAtTime(0.0001, t + d);
  g.connect(fx);
  if (air) {
    const src = ctx.createBufferSource(),
      bp = ctx.createBiquadFilter();
    src.buffer = noise;
    bp.type = 'bandpass';
    bp.frequency.setValueAtTime(freq, t);
    bp.frequency.exponentialRampToValueAtTime(end, t + d);
    src.connect(bp).connect(g);
    src.start(t, Math.random() * 0.5);
    src.stop(t + d);
  } else {
    const osc = ctx.createOscillator();
    osc.frequency.setValueAtTime(freq, t);
    osc.frequency.exponentialRampToValueAtTime(end, t + d);
    osc.connect(g);
    osc.start(t);
    osc.stop(t + d);
  }
}
function hiss(a: number, b: number, d: number, v: number) {
  wave(a, b, d, v, 0, true);
}
function notes(seq: number[], v = 0.145) {
  seq.forEach((f, i) => wave(f, f, 0.34, v, 0.085 * i));
}
let lastBlock = -1;
export function sound(name: string, id = 0, gain = 1) {
  if (!ctx) return;
  switch (name) {
    case 'navigate':
      wave(490, 660, 0.065, 0.065);
      break;
    case 'select':
      notes([660, 880], 0.09);
      break;
    case 'deny':
      if (ctx.currentTime - lastBlock < 0.24) return;
      lastBlock = ctx.currentTime;
      wave(268, 121, 0.115, 0.36);
      wave(195, 86, 0.16, 0.29, 0.099);
      rumble();
      break;
    case 'empty':
      wave(240, 110, 0.23, 0.32);
      hiss(900, 260, 0.17, 0.26);
      break;
    case 'hit':
      wave(171, 41, 0.46, 0.75);
      hiss(4600, 240, 0.4, 0.8);
      wave(350, 1120, 0.23, 0.22, 0.09);
      rumble(true);
      break;

    case 'hop':
      wave(220, 635, 0.16, 0.21);
      break;
    case 'tap':
      wave(380, 230, 0.09, 0.11);
      break;
    case 'exposed':
      notes([520, 380], 0.16);
      break;
    case 'danger':
      notes([620, 730], 0.13);
      break;
    case 'soon':
      notes([587, 659, 740], 0.14);
      break;
    case 'hatch':
      hiss(3500, 600, 0.26, 0.62);
      notes([440, 554, 659, 880, 1108], 0.22);
      break;

    case 'poof':
      wave(560, 135, 0.3, 0.33 * gain, 0.042);
      wave(2300, 340, 0.37, 0.58 * gain, 0.052, true);
      break;
    case 'lost':
      wave(245, 1130, 0.34, 0.2);
      notes([392, 294, 147]);
      break;
    case 'flap':
      hiss(1300 + Math.random() * 400, 180, 0.22, 0.32 * gain);
      wave(135, 69, 0.125, 0.09 * gain);
      break;
    case 'land':
      wave(118, 61, 0.22, 0.2);
      break;
    case 'bounce':
      wave(440, 236, 0.12, 0.13 * gain);
      break;
    case 'low':
      notes([392, 330], 0.1);
      break;
    case 'spent':
      notes([294, 174], 0.24);
      break;
    case 'full':
      notes([587, 740], 0.065);
      break;
    case 'feather':
      wave([587, 659, 740, 880, 988][id], 1175, 0.23, 0.16);
      break;
    case 'crystal':
      notes([587, 880, 1175, 1480]);
      break;
    case 'pickup':
      notes(
        [
          [392, 494, 587, 784],
          [440, 554, 659, 880],
          [494, 587, 740, 988],
        ][id],
        0.2
      );
      wave(660, 1460, 0.35, 0.1);
      rumble();
      break;
    case 'combo':
      notes(
        [440, 660, 880].map(f => f * (1 + 0.13 * id)),
        0.18
      );
      break;
    case 'use':
      if (id === 0) {
        hiss(340, 3800, 0.66, 0.64);
        wave(275, 880, 0.44, 0.24);
      }
      if (id === 1) {
        hiss(2300, 140, 0.73, 0.68);
        wave(210, 42, 0.68, 0.47);
      }
      if (id === 2) {
        wave(1400, 136, 0.28, 0.22);
        hiss(6400, 980, 0.37, 0.46);
      }
      break;
    case 'end':
      if (id === 1) {
        wave(128, 32, 0.54, 0.67);
        hiss(1900, 130, 0.48, 0.71);
      } else {
        hiss(id === 0 ? 1440 : 4800, 370, 0.27, 0.32);
        wave(id === 0 ? 550 : 980, 240, 0.21, 0.2);
      }
      break;
    case 'ready':
      notes(
        [
          [587, 880],
          [440, 659],
          [740, 1109],
        ][id],
        0.21
      );
      break;
    case 'win':
      notes([294, 370, 440, 554, 587, 880]);
      break;
    case 'lose':
      notes([440, 370, 294, 220]);
      break;
  }
}
