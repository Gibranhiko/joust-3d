import { egg } from './core/balance';
import * as T from 'three';

import { sweat } from './poof';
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
  const drop = new T.Sprite(sweat),
    fracture = crack.clone();
  obj.add(drop, fracture);
  drop.renderOrder = 5;
  const inv = new T.Quaternion();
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
      opening = age >= egg.escapeSeconds;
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

    drop.visible = !opening;
    const tremble = Math.sin(time * (danger ? 32 : 6)) * (danger ? 0.095 : 0.032);
    const height = 0.85 + tremble - 0.026 * Math.max(-6, Math.min(6, vy));
    drop.position.set(0.86 * Math.cos(yaw), height, -0.86 * Math.sin(yaw));
    drop.position.applyQuaternion(inv.copy(obj.quaternion).invert()).divide(obj.scale);
    drop.scale.setScalar((danger ? 0.93 : 0.7) + tremble);

    fracture.visible = opening;
    mat.opacity = age >= 0 && age < egg.protectedSeconds ? 0.775 + 0.225 * Math.cos(age * 15) : 1;
    mat.emissive.setHex(opening ? 0xffcd65 : hero ? 0xffc848 : 0xfff9e1);
    mat.emissiveIntensity = opening
      ? (age - egg.escapeSeconds) * 3
      : age < egg.protectedSeconds
        ? 0.26
        : 0.04;
  };
}
