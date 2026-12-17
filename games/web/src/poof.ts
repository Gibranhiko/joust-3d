import * as T from 'three';

function texture(kind: 'puff' | 'star' | 'shell' | 'drop') {
  const canvas = document.createElement('canvas');
  canvas.width = canvas.height = 128;
  const c = canvas.getContext('2d')!;
  if (kind === 'puff') {
    const g = c.createRadialGradient(53, 38, 9, 64, 64, 62);
    g.addColorStop(0, '#fffef4');
    g.addColorStop(0.7, '#fff4dcec');
    g.addColorStop(0.91, '#dacbebd9');
    g.addColorStop(1, '#c0bbdd00');
    c.fillStyle = g;
    c.fillRect(0, 0, 128, 128);
  } else if (kind === 'drop') {
    const d = new Path2D('M44 8 C42 45 13 69 28 97 C47 135 112 121 101 78 Q96 51 44 8Z');
    const g = c.createLinearGradient(0, 8, 0, 115);
    g.addColorStop(0, '#1476fa');
    g.addColorStop(0.68, '#28c7ff');
    g.addColorStop(1, '#b9ffff');
    c.lineWidth = 10;
    c.strokeStyle = '#133369';
    c.stroke(d);
    c.fillStyle = g;
    c.fill(d);
    c.fillStyle = 'white';
    c.beginPath();
    c.ellipse(78, 71, 7, 15, -0.52, 0, Math.PI * 2);
    c.fill();
  } else {
    const path = new Path2D(
      kind === 'star'
        ? 'M64 3 Q72 58 122 64 Q72 70 64 125 Q56 70 6 64 Q56 58 64 3Z'
        : 'M13 24 L42 44 L68 16 L90 43 L116 32 Q102 103 44 113Z'
    );
    c.lineWidth = 6;
    c.strokeStyle = kind === 'star' ? '#ff9620' : '#dcb173';
    c.stroke(path);
    c.fillStyle = kind === 'star' ? '#fff37a' : '#fff6da';
    c.fill(path);
  }
  const map = new T.CanvasTexture(canvas);
  map.colorSpace = T.SRGBColorSpace;
  return map;
}
const puff = texture('puff'),
  star = texture('star'),
  shell = texture('shell');
export const sweat = new T.SpriteMaterial({
  map: texture('drop'),
  transparent: true,
  depthWrite: false,
});
// The visual clock advances during hitstop, but freezes when paused.
export function poofs(scene: T.Scene) {
  const clouds: {
    start: number;
    reverse: boolean;
    group: T.Group;
    materials: T.SpriteMaterial[];
  }[] = [];
  function spawn(p: T.Vector3, start: number, reverse = false) {
    const group = new T.Group();
    group.position.copy(p);
    group.position.y += 1.3;
    const materials = [puff, star, shell].map(
      map => new T.SpriteMaterial({ map, transparent: true, depthWrite: false })
    );
    for (let i = 0; i < (reverse ? 19 : 15); i++) {
      const sprite = new T.Sprite(materials[i < 10 ? 0 : i < 15 ? 1 : 2]);
      sprite.renderOrder = i < 10 ? 1 : 3;
      group.add(sprite);
    }
    scene.add(group);
    clouds.push({ group, materials, start, reverse });
  }
  function draw(now: number) {
    for (let j = clouds.length - 1; j >= 0; j--) {
      const { group, materials, start, reverse } = clouds[j];
      const age = now - start;
      if (age >= 0.64) {
        scene.remove(group);
        materials.forEach(m => m.dispose());
        clouds.splice(j, 1);
        continue;
      }
      group.visible = age >= 0;
      if (age < 0) continue;
      const f = age / 0.64,
        expand = 1 - Math.pow(1 - f, 4);
      materials[0].opacity = 1 - T.MathUtils.smoothstep(f, 0.17, 0.81);
      materials[1].opacity = materials[2].opacity = 1 - T.MathUtils.smoothstep(f, 0.5, 1);
      materials[2].rotation = f * 5;
      group.children.forEach((s, i) => {
        const a = i * 2.39996;
        const fleck = i >= 10,
          r = (fleck ? 3.4 : 1.96) * expand;
        s.position.set(
          Math.cos(a) * r,
          Math.sin(2.4 * a) * r * 0.5 + f * (i >= 15 ? 5 - f * 7 : 1.15),
          Math.sin(a) * r
        );
        const size = fleck
          ? 0.48 + 0.25 * Math.sin(i)
          : (reverse ? 1.6 : 2.65) * (0.78 + 0.19 * Math.sin(i));
        s.scale.setScalar(size * Math.min(1, age / 0.042) * (1 - f * 0.6));
      });
    }
  }
  return { spawn, draw, clear: () => draw(Infinity) };
}
