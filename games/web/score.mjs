// Floating Feathers, 64 bars in D major. Render with node score.mjs <output.wav>
import { writeFileSync } from 'node:fs';
const R = 32000,
  B = 60 / 92,
  N = Math.round(256 * B * R),
  L = new Float32Array(N),
  Q = new Float32Array(N);
const { sin, exp, PI } = Math,
  tau = 2 * PI;
let seed = 75;
function rnd() {
  seed = (seed * 16807) % 2147483647;
  return seed / 2147483647;
}
function sound(at, d, v, pan, fn) {
  let n = (Math.round(at * B * R) + N) % N;
  for (let i = 0; i < d * R; i++) {
    const t = i / R,
      x = fn(t) * v * Math.min(1, (d - t) * 50);
    L[n] += x * (1 - pan);
    Q[n] += x * (1 + pan);
    if (++n === N) n = 0;
  }
}
function note(at, key, len, v, pan = 0, kind = 0) {
  const w = tau * 440 * 2 ** ((key - 69) / 12),
    d = len * B;
  sound(at, d, v, pan, t => {
    const a = w * t + (0.004 * sin(t * 26) * w) / 150;
    if (kind === 1)
      return (
        Math.min(1, t * 80, (d - t) * 14) *
        exp(-1.3 * t) *
        (sin(w * t) + 0.23 * sin(w * t * 2) + 0.11 * sin(w * t * 3))
      );
    if (kind === 2)
      return (
        (1 - exp(-90 * t)) *
        exp(-3 * t) *
        (sin(a + 0.42 * sin(a * 2.01) * exp(-5 * t)) +
          0.21 * sin(a * 3.01) * exp(-5 * t) +
          0.17 * sin(a * 1.004))
      );
    return (
      (1 - exp(-95 * t)) *
      exp(-1.32 * t) *
      (sin(a + 0.62 * exp(-6 * t) * sin(2 * a)) + 0.25 * sin(a * 1.002) + 0.12 * sin(2 * a))
    );
  });
}
const chords = [
  [31, 54, 57, 59, 62, 69],
  [33, 55, 59, 61, 64],
  [30, 52, 57, 61, 66],
  [35, 54, 57, 62, 66],
  [28, 55, 59, 62, 66],
  [33, 55, 59, 62, 64],
  [26, 54, 57, 61, 64],
  [38, 48, 54, 57, 64],
];
const melody = [
  [78, 81, 83, 81, 78],
  [76, 73, 71, 69],
  [73, 76, 78, 81],
  [78, 74, 73],
  [71, 74, 78, 76],
  [76, 73, 71, 69],
  [69, 73, 76, 78],
  [76, 74, 69],
];
for (let bar = 0; bar < 64; bar++) {
  const b = bar * 4,
    k = bar % 8,
    section = bar >> 3,
    bridge = section === 4 || section === 5;
  const j = bridge ? [4, 2, 0, 3, 4, 5, 2, 3][k] : k;
  const [bass, ...keys] = chords[j];
  const beat = bar >= 6 && bar < 62 && section !== 4;
  for (const [i, key] of keys.entries()) {
    const p = i * 0.14 - 0.29;
    note(b + i * 0.022, key, 3.94, 0.092, p);
    if (k % 2 || section === 5) note(b + 2.57 + i * 0.013, key, 1.12, 0.046, p);
  }
  if (bar > 2) {
    note(b, bass, 1.65, 0.32, 0, 1);
    note(b + 1.81, bass + 12, 0.48, 0.145, 0, 1);
    note(b + 2.55, bass, 1.16, 0.26, 0, 1);
  }
  if ([1, 2, 3, 5, 6, 7].includes(section) && bar < 62) {
    const phrase = melody[j],
      offset = section === 3 || section === 6 ? 0.55 : 0;
    phrase.forEach((key, i) => {
      if ((section === 1 && i % 2) || (section === 7 && k % 2) || (section === 5 && i === 0))
        return;
      const at = b + [0, 0.78, 1.55, 2.26, 2.82][i] + offset;
      note(at, key, 1.55, 0.119, -0.15, 2);
      note(at + 0.75, key, 1.4, 0.035, 0.37, 2);
      if (section === 6 && i === 1) note(at, key - 12, 1, 0.055, 0.18, 2);
    });
  }
  if (!beat) continue;
  for (const hit of [0, k % 2 ? 1.56 : 1.8, 2.55, ...(k === 7 ? [3.78] : [])])
    sound(
      b + hit,
      0.42,
      hit === 0 ? 0.62 : 0.47,
      0,
      t => sin(tau * (47 * t + 1.38 * (1 - exp(-62 * t)))) * exp(-11 * t)
    );
  for (const hit of [1.03, 3.03]) {
    let lp = 0;
    sound(b + hit, 0.26, 0.28, 0.05, t => {
      lp += 0.45 * (rnd() * 2 - 1 - lp);
      return 0.65 * sin(1190 * t) * exp(-29 * t) + 1.65 * lp * exp(-17 * t);
    });
  }
  for (let i = 0; i < 8; i++) {
    let prev = 0;
    sound(
      b + Math.floor(i / 2) + (i % 2 ? 0.565 : 0.01) + rnd() * 0.014,
      0.145,
      i % 2 ? 0.052 : 0.034,
      i % 2 ? 0.32 : -0.22,
      t => {
        const x = rnd() - 0.5,
          y = x - prev;
        prev = x;
        return y * exp(-t * (i === 7 ? 24 : 52));
      }
    );
  }
}
const buf = Buffer.alloc(N * 4 + 44);
buf.write('RIFF');
buf.writeUInt32LE(buf.length - 8, 4);
buf.write('WAVEfmt ', 8);
buf.writeUInt32LE(16, 16);
buf.writeUInt16LE(1, 20);
buf.writeUInt16LE(2, 22);
buf.writeUInt32LE(R, 24);
buf.writeUInt32LE(R * 4, 28);
buf.writeUInt16LE(4, 32);
buf.writeUInt16LE(16, 34);
buf.write('data', 36);
buf.writeUInt32LE(N * 4, 40);
for (const [side, arr] of [L, Q].entries()) {
  let lp = 0;
  for (let i = 0; i < N; i++) {
    const echo = arr[(i + N - Math.round(R * (side ? 0.177 : 0.124))) % N];
    lp += 0.61 * (arr[i] + echo * 0.105 - lp);
    buf.writeInt16LE(
      Math.round(29600 * Math.tanh(lp * 1.32 + (rnd() - 0.5) * 0.002)),
      44 + i * 4 + side * 2
    );
  }
}
writeFileSync(process.argv[2] || 'Floating-Feathers.wav', buf);
