import * as T from 'three';
import { terrain } from './core/island';

export function relics(scene: T.Scene, pads: { x: number; y: number; z: number }[]) {
  const sites = [
    ...[
      [80, 31],
      [-73, 53],
      [-52, -80],
      [12, -72],
    ].map(([x, z]) => ({ x, z, y: terrain(x, z) })),
    ...[4, 11, 17].map(i => ({ ...pads[i], x: pads[i].x + 5 })),
  ];
  const shell = new T.SphereGeometry(0.72, 16, 12).scale(1, 1.36, 1);
  const enamel = new T.MeshStandardMaterial({
    color: 0x6025b5,
    emissive: 0x26094c,
    roughness: 0.28,
  });
  const band = new T.TorusGeometry(0.73, 0.065, 6, 24);
  const gold = new T.MeshStandardMaterial({ color: 0xffde51, emissive: 0xae5400 });
  const star = new T.OctahedronGeometry(0.28).scale(0.8, 1.5, 0.8);
  const eggs = sites.map(({ x, y, z }) => {
    const egg = new T.Mesh(shell, enamel);
    egg.position.set(x, y + 1.5, z);
    const ring = new T.Mesh(band, gold);
    ring.rotation.x = 1.57;
    egg.add(ring);
    for (let i = 0; i < 4; i++) {
      const gem = new T.Mesh(star, gold);
      gem.position.set(0.72 * Math.cos((i * Math.PI) / 2), 0, 0.72 * Math.sin((i * Math.PI) / 2));
      egg.add(gem);
    }
    scene.add(egg);
    return egg;
  });
  return (t: number, mask: number, player?: T.Vector3) => {
    let found = 0;
    eggs.forEach((egg, i) => {
      const bit = 1 << i;
      egg.visible = !(mask & bit);
      if (!egg.visible) return;
      egg.rotation.y = t + i;
      const p = egg.position;
      p.y = sites[i].y + 1.5 + Math.sin(t * 2 + i) * 0.18;
      if (player && Math.hypot(p.x - player.x, p.y - player.y - 1.4, p.z - player.z) < 2.45) {
        egg.visible = false;
        found |= bit;
      }
    });
    return found;
  };
}
