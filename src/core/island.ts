type Point = { x: number; y: number; z: number };
const tau = Math.PI * 2;
const clamp = (x: number, lo: number, hi: number) => Math.max(lo, Math.min(hi, x));
export const radius = 112.5;
export function terrain(x: number, z: number) {
  const hill = (u: number, v: number, w: number, h: number) =>
    h * Math.max(0, 1 - ((x - u) ** 2 + (z - v) ** 2) / (w * w)) ** 2;
  return hill(-80, 8, 29, 10) + hill(79, 0, 25, 8) + hill(-5, 86, 23, 6);
}
export const pads: { x: number; y: number; z: number; r: number }[] = [];
function island(x: number, y: number, z: number, r: number) {
  pads.push({ x, y, z, r });
}
island(0, 0, 0, radius);
for (let i = 0; i < 16; i++) {
  const a = (i * tau) / 16,
    d = i % 2 ? 63 : 33;
  island(Math.sin(a) * d, i % 2 ? 10 : 16 + (i % 8) * 2, Math.cos(a) * d, i % 2 ? 11 : 9);
}

island(0, 15, -87, 16);
export const pillars: { x: number; z: number; r: number }[] = [];

pillars.push({ x: 0, z: -99, r: 3.5 });
for (const side of [-1, 1]) {
  for (let j = 0; j < 6; j++) {
    const x = side * (14 - j * 1.8),
      z = -81 - j * 3.4,
      r = 3.2;
    pillars.push({ x, z, r });
  }
}
export function crosses(a: Point, b: Point, x: number, z: number, r: number) {
  const dx = b.x - a.x,
    dz = b.z - a.z;
  const t = clamp(((x - a.x) * dx + (z - a.z) * dz) / (dx * dx + dz * dz || 1), 0, 1);
  return a.y + (b.y - a.y) * t < 13.25 && Math.hypot(a.x + t * dx - x, a.z + t * dz - z) < r;
}
export function occluded(a: Point, b: Point) {
  return Math.min(a.z, b.z) < -77 && pillars.some(q => crosses(a, b, q.x, q.z, q.r));
}
export function walls(p: Point, oldY: number, height: number, radius: number, v: Point) {
  if (oldY < 12.8 && p.z < -76)
    for (const rock of pillars) {
      const x = p.x - rock.x,
        z = p.z - rock.z,
        d = Math.hypot(x, z);
      if (d < rock.r + radius) {
        const nx = d ? x / d : 1,
          nz = d ? z / d : 0,
          inward = Math.min(0, v.x * nx + v.z * nz);
        p.x = rock.x + nx * (rock.r + radius);
        p.z = rock.z + nz * (rock.r + radius);
        v.x -= nx * inward;
        v.z -= nz * inward;
      }
    }
  for (const q of pads) {
    if (!q.y || oldY >= q.y - 0.01 || p.y + height <= q.y - 4) continue;
    const dx = p.x - q.x,
      dz = p.z - q.z,
      d = Math.hypot(dx, dz);
    if (d >= q.r + radius) continue;
    if (oldY + height <= q.y - 4 + 0.001 && v.y > 0) {
      p.y = q.y - 4 - height;
      v.y = -1.8;
      continue;
    }
    const x = d ? dx / d : 1,
      z = d ? dz / d : 0;
    p.x = q.x + x * (q.r + radius);
    p.z = q.z + z * (q.r + radius);
    const inward = Math.min(0, v.x * x + v.z * z);
    v.x -= x * inward;
    v.z -= z * inward;
  }
}
export function blocked(a: Point, b: Point) {
  if (Math.min(a.y, b.y) < 13 && occluded(a, b)) return true;
  return pads.some(q => {
    if (!q.y || Math.min(a.y, b.y) >= q.y - 0.01 || Math.max(a.y, b.y) < q.y - 4) return false;
    const t = clamp((q.y - 2 - a.y) / (b.y - a.y || 0.001), 0, 1);
    return Math.hypot(a.x + (b.x - a.x) * t - q.x, a.z + (b.z - a.z) * t - q.z) < q.r;
  });
}
export function floor(p: Point, y = p.y) {
  let h = terrain(p.x, p.z);
  for (const a of pads)
    if (a.y <= y + 0.01 && a.y > h && Math.hypot(a.x - p.x, a.z - p.z) < a.r) h = a.y;
  return h;
}

export function treasures(put: (x: number, z: number, gem?: boolean, y?: number) => void) {
  for (let i = 0; i < 22; i++) {
    const a = (i * 2 * Math.PI) / 22;
    put(47 * Math.sin(a), 47 * Math.cos(a));
  }
  for (let i = 0; i < 30; i++) {
    const a = ((i + 0.5) * 2 * Math.PI) / 30;
    const x = 88 * Math.sin(a),
      z = 88 * Math.cos(a);
    put(x, z < -80 && Math.abs(x) < 17 ? -64 : z);
  }
  for (let i = 1; i <= 8; i++) {
    const z = -i * 9;
    put(-4 * Math.sin(z * 0.1), z);
  }
  for (const side of [-1, 1])
    for (const d of [15, 29, 62, 74, 101]) put(side * d, 6 * Math.sin(side * d * 0.07));
  for (const [x, z] of [
    [0, -85],
    [-6, -80],
    [80, 0],
    [-80, 8],
    [-5, 86],
  ])
    put(x, z, true);
  for (const i of [1, 5, 9, 13, 17]) {
    const p = pads[i];
    put(p.x + 4, p.z, true, p.y);
  }
}
