import { contact, movement } from './balance';

type Point = { x: number; y: number; z: number };
type Island = Point & { r: number };
type Candidate = { id: number; p: Point; v: Point };
type Aim = { id: number; miss: number; alignment: number; dx: number; dz: number; t: number };
const angle = (a: number) => Math.atan2(Math.sin(a), Math.cos(a));
const limit = (x: number, cap: number) => Math.max(-cap, Math.min(cap, x));

// A short forecast of the current descent. Use the same velocity targets as move().
export function forecast(
  p: Point,
  v: Point,
  input: Point,
  dive: boolean,
  pads: readonly Island[],
  terrain: (x: number, z: number) => number
) {
  const damping = input.x || input.z ? 5 : 2.1;
  const vertical = dive ? movement.diveVy : -8;
  const verticalRate = dive ? 6 : 2.6;
  const at = (t: number) => {
    const f = (1 - Math.exp(-damping * t)) / damping;
    return {
      x: p.x + v.x * f + input.x * movement.air * (t - f),
      z: p.z + v.z * f + input.z * movement.air * (t - f),
      y: p.y + vertical * t + ((v.y - vertical) * (1 - Math.exp(-verticalRate * t))) / verticalRate,
    };
  };
  let landing: Point | undefined;
  let until = 2;
  let previous = p.y;
  for (let i = 1; i <= 40; i++) {
    const q = at(i / 20);
    let y = terrain(q.x, q.z);
    for (const pad of pads)
      if (pad.y <= previous && pad.y > y && (q.x - pad.x) ** 2 + (q.z - pad.z) ** 2 < pad.r ** 2)
        y = pad.y;
    if (q.y <= y) {
      until = (i - 1 + Math.max(0, (previous - y) / Math.max(0.001, previous - q.y))) / 20;
      landing = { ...at(until), y };
      break;
    }
    previous = q.y;
  }
  return { at, until, landing };
}

export class DiveGuide {
  target?: Aim;
  landing?: Point;
  ready = false;
  private committed = false;
  private assist = false;
  private correction = 0;
  reset() {
    this.target = this.landing = undefined;
    this.ready = this.committed = this.assist = false;
    this.correction = 0;
  }
  update(
    p: Point,
    v: Point,
    input: Point,
    dive: boolean,
    level: number,
    candidates: Candidate[],
    pads: readonly Island[],
    terrain: (x: number, z: number) => number,
    dt: number
  ) {
    const path = forecast(p, v, input, dive, pads, terrain);
    this.landing = path.landing;
    const prior = this.target?.id;
    const stick = Math.hypot(input.x, input.z);
    let best: Aim | undefined,
      cost = Infinity;
    for (const b of candidates) {
      if (this.committed && dive && b.id !== prior) continue;
      const dx = b.p.x - p.x,
        dz = b.p.z - p.z;
      const range = Math.hypot(dx, dz);
      if (range > 14 || p.y - b.p.y < contact.height || p.y - b.p.y > 32) continue;
      const gap = (t: number) => path.at(t).y - b.p.y - b.v.y * t - contact.height;
      let lo = 0,
        hi = path.until;
      if (gap(hi) > 0) continue;
      for (let i = 0; i < 9; i++) {
        const mid = (lo + hi) / 2;
        if (gap(mid) > 0) lo = mid;
        else hi = mid;
      }
      const hit = path.at(hi);
      const tx = dx + b.v.x * hi,
        tz = dz + b.v.z * hi;
      const miss = Math.hypot(tx + p.x - hit.x, tz + p.z - hit.z);
      if (miss > 4.25) continue;
      const alignment = (input.x * dx + input.z * dz) / Math.max(0.001, stick * range);
      const score = miss + hi * 0.5 - alignment * 0.65 - (prior === b.id ? 0.6 : 0);
      if (score < cost) {
        cost = score;
        best = { id: b.id, miss, alignment, dx: tx, dz: tz, t: hi };
      }
    }
    this.target = best;
    this.ready =
      !!best &&
      v.y <= contact.maxStompVy &&
      best.miss <= (dive ? contact.diveRadius : contact.radius);
    if (dive && !this.committed) this.assist = !!best && stick > 0.18 && best.alignment > 0.3;
    this.committed = dive;
    if (!dive || !best || stick < 0.15 || best.alignment < 0 || !level) {
      this.assist = false;
      this.correction = 0;
    }
    if (!this.assist || !best) return 0;
    const delta = angle(Math.atan2(best.dz, best.dx) - Math.atan2(input.z, input.x));
    const blend = best.alignment > 0.72 ? (level === 2 ? 0.45 : 0.25) : 0.1;
    this.correction += limit(limit(delta * blend, 0.45) - this.correction, dt * 1.4);
    return this.correction;
  }
}
