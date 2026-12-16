import * as T from 'three';

// Children share geometry and materials across eggs.
const round = new T.SphereGeometry(1, 12, 8);
const ink = new T.MeshBasicMaterial({ color: 0x192039 });
const white = new T.MeshBasicMaterial({ color: 0xfff9de });
const gold = new T.MeshBasicMaterial({ color: 0xffdb53 });
const face = new T.Group();
function part(
  x: number,
  y: number,
  z: number,
  w: number,
  h: number,
  d: number,
  mat: T.Material,
  rot = 0
) {
  const m = new T.Mesh(round, mat);
  m.position.set(x, y, z);
  m.scale.set(w, h, d);
  m.rotation.z = rot;
  face.add(m);
}
for (const side of [-1, 1]) {
  part(0.29 * side, 0.12, 0.76, 0.215, 0.254, 0.11, white);
  part(0.28 * side, 0.13, 0.85, 0.121, 0.179, 0.054, ink);
  part(0.28 * side - 0.04, 0.19, 0.9, 0.038, 0.042, 0.02, white);
  part(0.29 * side, 0.43, 0.69, 0.185, 0.036, 0.035, ink, -side * 0.34);
}
part(0, -0.14, 0.85, 0.095, 0.084, 0.035, ink);
part(0, 0.78, 0.32, 0.14, 0.165, 0.1, gold);
const crackGeo = new T.BufferGeometry().setFromPoints(
  [
    [-0.17, 0.85, 0.24],
    [0.09, 0.62, 0.62],
    [-0.18, 0.42, 0.76],
    [0.04, 0.2, 0.85],
    [-0.1, -0.08, 0.88],
    [0.15, -0.38, 0.79],
    [-0.12, -0.72, 0.49],
  ].map(v => new T.Vector3(...v))
);
const crack = new T.Line(crackGeo, new T.LineBasicMaterial({ color: 0x311534 }));
export function livingEgg(obj: T.Mesh, hero: boolean) {
  const eyes = face.clone(),
    fracture = crack.clone();
  obj.add(eyes, fracture);
  fracture.visible = false;
  const mat = obj.material as T.MeshStandardMaterial;
  mat.transparent = true;
  return (
    time: number,
    age: number,
    grounded: boolean,
    vy: number,
    lean: number,
    danger: boolean,
    yaw: number
  ) => {
    const airborne = age < 0,
      opening = age >= 5;
    const squeeze = grounded ? Math.max(0, 1 - age * 6) * 0.18 : 0;
    const wobble = Math.sin(time * (danger ? 26 : 10)) * (danger ? 0.125 : 0.058);
    const stretch = opening
      ? 0.08 * Math.sin(time * 38)
      : grounded
        ? -squeeze
        : Math.min(0.18, Math.abs(vy) * 0.023);
    obj.scale.set(1 - stretch * 0.5, 1.35 + stretch, 1 - stretch * 0.5);
    obj.rotation.order = 'YXZ';
    obj.rotation.y = yaw;
    obj.rotation.z = airborne
      ? time * 8
      : lean * 0.26 + wobble + (grounded ? 0 : 0.27 * Math.sin(time * 13));
    obj.rotation.x = grounded ? 0 : Math.max(-0.28, Math.min(0.28, vy * 0.05));
    eyes.scale.y = danger ? 1.18 : 1;
    fracture.visible = opening;
    mat.opacity = age >= 0 && age < 1.5 ? 0.775 + 0.225 * Math.cos(age * 15) : 1;
    mat.emissive.setHex(opening ? 0xffcd65 : hero ? 0xffc848 : 0xfff9e1);
    mat.emissiveIntensity = opening ? (age - 5) * 3 : age < 1.5 ? 0.26 : 0.04;
  };
}
