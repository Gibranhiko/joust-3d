import * as T from 'three';
const ink = ['#59ffd5', '#ff8757', '#dbadff'];
const shapes = [
  'M15 29 Q36 13 80 27 L87 36 Q48 26 14 40 Z M22 45 Q50 34 77 43 L70 52 Q47 48 29 55Z M33 60 Q53 53 66 57 L57 66 L40 68Z M42 73 L55 70 L40 87Z',
  'M49 12 Q75 33 61 48 Q76 43 76 31 C101 80 50 98 29 77 Q10 59 33 36 L37 52 Q55 35 49 12Z',
  'M51 14 L78 14 L56 44 L76 44 L32 89 L43 56 L23 56Z',
];
export function drawBadge(
  canvas: HTMLCanvasElement,
  id: number,
  progress: number,
  active: boolean,
  t: number
) {
  const c = canvas.getContext('2d')!;
  c.setTransform(canvas.width / 100, 0, 0, canvas.height / 100, 0, 0);
  c.clearRect(0, 0, 100, 100);
  c.fillStyle = '#0a1530';
  c.beginPath();
  c.arc(50, 50, 46, 0, Math.PI * 2);
  c.fill();
  c.strokeStyle = '#3e526d';
  c.lineWidth = 6;
  c.stroke();
  if (id < 0) {
    c.strokeStyle = '#b1c6de';
    c.beginPath();
    c.ellipse(50, 50, 17, 23, 0, 0, Math.PI * 2);
    c.stroke();
    return;
  }
  c.strokeStyle = active ? 'white' : ink[id];
  c.beginPath();
  c.arc(50, 50, 46, -Math.PI / 2, Math.PI * (2 * progress - 0.5));
  c.stroke();
  c.save();
  c.translate(50, 50);
  const k = active ? 0.93 + 0.07 * Math.sin(t * 23) : 0.88;
  c.scale(k, k);
  c.translate(-50, -50);
  c.fillStyle = ink[id];
  c.fill(new Path2D(shapes[id]));
  if (id === 1) {
    c.fillStyle = '#fff0a0';
    c.fill(new Path2D('M48 49 Q74 76 50 81 Q30 76 48 49Z'));
  }
  c.restore();
}
const labels = ink.map((_, id) => {
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = 128;
  drawBadge(canvas, id, 1, false, 0);
  const map = new T.CanvasTexture(canvas);
  map.colorSpace = T.SRGBColorSpace;
  return new T.SpriteMaterial({ map, depthWrite: false });
});
export function badge(id: number) {
  const icon = new T.Sprite(labels[id]);
  icon.position.y = 1.62;
  icon.scale.set(1.25, 0.93, 1);
  return icon;
}
const bolt = new T.Shape();
bolt.moveTo(-0.15, 0);
bolt.lineTo(0.08, 0.48);
bolt.lineTo(-0.1, 0.48);
bolt.lineTo(0.24, 1.24);
bolt.lineTo(0.59, 1.24);
bolt.lineTo(0.28, 0.68);
bolt.lineTo(0.53, 0.68);
const lightning = new T.ExtrudeGeometry(bolt, { depth: 0.12, bevelEnabled: false });
const ring = new T.TorusGeometry(1, 0.046, 5, 32),
  sphere = new T.SphereGeometry(1, 10, 8),
  shard = new T.OctahedronGeometry();
function makeSet(id: number) {
  const group = new T.Group(),
    fx = new T.Group();
  const solid = new T.MeshBasicMaterial({ color: ink[id], side: T.DoubleSide });
  const glow = new T.MeshBasicMaterial({
    color: ink[id],
    transparent: true,
    opacity: 0.42,
    depthWrite: false,
  });
  const bright = new T.MeshBasicMaterial({ color: 0xffef92 });
  function part(
    g: T.BufferGeometry,
    x: number,
    y: number,
    z: number,
    w: number,
    h: number,
    d: number,
    material = solid,
    parent = group
  ) {
    const m = new T.Mesh(g, material);
    m.position.set(x, y, z);
    m.scale.set(w, h, d);
    parent.add(m);
    return m;
  }
  if (id === 0) {
    for (const j of [-1, 1])
      for (let i = 0; i < 3; i++)
        part(sphere, j * (0.98 + i * 0.21), 2.98 + i * 0.22, -0.26, 0.18, 0.52, 0.14).rotation.z =
          -j * 0.85;
    for (let i = 0; i < 3; i++)
      part(ring, 0, 0.6 + i * 1.45, 0, 1.35 + i * 0.47, 1.35 + i * 0.47, 1, solid, fx).rotation.x =
        1.42;
    part(ring, 0, 2.3, 0, 1.16, 1.16, 0.9).rotation.x = 1.65;
  } else if (id === 1) {
    for (let j = -2; j <= 2; j++)
      part(
        shard,
        j * 0.24,
        4.4 - 0.12 * Math.abs(j),
        -0.38,
        0.27,
        1.08 - 0.21 * Math.abs(j),
        0.29,
        j % 2 ? solid : bright
      ).rotation.z = -j * 0.27;
    for (const j of [-1, 1]) part(shard, j * 1.1, 3.15, -0.25, 0.23, 0.35, 0.22);
    part(sphere, 0, 2, 0, 2.25, 2.8, 2.25, glow, fx);
    for (let i = -1; i <= 1; i++) part(shard, i * 0.8, 4, 0, 0.46, 3, 0.47, glow, fx);
  } else {
    for (const j of [-1, 1]) {
      part(lightning, j * 0.77, 3.65, -0.46, j, 1, 1).rotation.z = -j * 0.28;
      part(sphere, j * 0.86, 1.65, -2.6, 0.15, 0.14, 3.6, glow, fx);
      part(sphere, j * 0.55, 2.15, -2.25, 0.07, 0.06, 2.8, solid, fx);
    }
  }
  group.add(fx);
  return group;
}
const templates = ink.map((_, id) => makeSet(id));
export function decorations(body: T.Group | T.Object3D) {
  const sets = templates.map(t => t.clone());
  let last = -1;
  return (id: number, on: boolean, t: number) => {
    if (last !== id) {
      if (last >= 0) body.remove(sets[last]);
      if (id >= 0) body.add(sets[id]);
      last = id;
    }
    if (id < 0) return;
    const fx = sets[id].children.at(-1)!;
    fx.visible = on;
    if (id === 0) fx.rotation.y = t * 10;
    if (id === 1) fx.scale.setScalar(1 + 0.05 * Math.sin(t * 32));
  };
}
