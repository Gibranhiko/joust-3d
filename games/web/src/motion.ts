import * as T from 'three';
export function rig(body: T.Object3D, name: string) {
  const pivot = (part: string, x: number, y: number, z: number) => {
    const node = body.getObjectByName(name + part)!,
      joint = new T.Group();
    joint.position.set(x, y, z);
    node.position.sub(joint.position);
    joint.add(node);
    body.add(joint);
    return joint;
  };
  const feet = [pivot('FootL', -0.5, 0.49, 0.08), pivot('FootR', 0.5, 0.49, 0.08)];
  const pilot = pivot('Pilot', 0, 2.35, 0),
    eyes = pivot('Eyes', 0, 1.68, 1.12);
  const scarf: T.Object3D[] = [];
  if (name === 'Alba') {
    let tail: T.Object3D = pilot;
    for (let i = 0; i < 7; i++) {
      const link = new T.Group();
      link.position.set(i ? 0 : -0.3, i ? 0 : 0.46, i ? -0.28 : -0.39);
      tail.add(link);
      const strip = new T.Mesh(
        new T.BoxGeometry(0.39, 0.068, 0.34),
        new T.MeshStandardMaterial({ color: i === 5 ? 0xffc455 : 0xff383b })
      );
      strip.position.z = -0.14;
      link.add(strip);
      tail = link;
      scarf.push(link);
    }
  }
  return (
    t: number,
    stride: number,
    speed: number,
    ground: boolean,
    tuck: number,
    reward: number,
    win: boolean
  ) => {
    const walk = ground ? Math.min(1, speed / 3) : 0,
      run = Math.min(1, speed / 13);
    const step = Math.sin(stride) * walk,
      hop = win ? Math.abs(Math.sin(t * 5)) : 0;
    feet.forEach((foot, i) => {
      const phase = step * (i ? 1 : -1);
      foot.position.y = 0.49 + Math.max(0, phase) * 0.38 + tuck * 0.16;
      foot.position.z = 0.01 - 0.31 * walk + Math.cos(stride) * walk * (i ? 1 : -1) * 0.38;
      foot.rotation.x = -tuck * 1.45 + phase * 0.49;
      foot.scale.set(1.35, 1.12, 1.38);
    });
    pilot.position.y = 2.35 + Math.abs(step) * 0.15 + 0.047 * Math.sin(t * 3) + hop * 0.12;
    pilot.rotation.x = run * 0.16 + reward * 0.23 + 0.045 * Math.sin(t * 3);
    pilot.rotation.y = ground && speed < 0.4 ? 0.29 * Math.sin(t * 1.5) : 0;
    pilot.rotation.z = step * 0.1 + reward * 0.14;
    eyes.scale.y = Math.max(0.06, 1 - 13 * Math.max(0, 0.077 - Math.abs((t % 3.9) - 2)));
    scarf.forEach((part, i) => {
      part.rotation.x =
        (i === 0 ? -0.36 + run * 0.57 : 0) + 0.13 * Math.sin(t * (5 + run * 9) - i * 0.93);
      part.rotation.y = (i === 0 ? 0.74 : 0) + 0.1 * Math.cos(t * 6 - i);
    });
  };
}
