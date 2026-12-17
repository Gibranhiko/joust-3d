import * as T from 'three';

import { radius, pillars, terrain, crosses, treasures } from './core/island';
export function valley(scene: T.Scene) {
  const ground = new T.RingGeometry(0.01, radius, 192, 86).rotateX(-Math.PI / 2);
  const xyz = ground.attributes.position;
  const paint = new T.BufferAttribute(new Float32Array(xyz.count * 3), 3);
  for (let i = 0; i < xyz.count; i++) {
    const x = xyz.getX(i),
      z = xyz.getZ(i),
      y = terrain(x, z),
      r = Math.hypot(x, z);
    xyz.setY(i, y + 0.018);
    const path = Math.min(
      Math.abs(r - 47),
      Math.abs(r - 88),
      Math.abs(x + 4 * Math.sin(z * 0.1)) + (z > 0 ? 20 : 0),
      Math.abs(z - 6 * Math.sin(x * 0.07))
    );
    const c = new T.Color(path < 2.3 ? 0xf3c976 : y > 5 ? 0xb9df64 : r > 74 ? 0x52b873 : 0x80d563);
    c.multiplyScalar(0.95 + Math.sin(x * 0.39) * Math.cos(z * 0.33) * 0.045);
    paint.setXYZ(i, c.r, c.g, c.b);
  }
  ground.setAttribute('color', paint);
  ground.computeVertexNormals();
  scene.add(
    new T.Mesh(ground, new T.MeshStandardMaterial({ vertexColors: true, flatShading: true }))
  );
  const pool = new T.Mesh(
    new T.CircleGeometry(1, 52).rotateX(-Math.PI / 2),
    new T.MeshStandardMaterial({ color: 0x28cfe5, roughness: 0.26 })
  );
  pool.scale.set(19, 1, 12);
  pool.position.set(0, 0.085, -70);
  scene.add(pool);
  const curtains: T.Mesh[] = [];
  const rockGeos = pillars.map(({ r, x, z }, i) =>
    new T.CylinderGeometry(i ? r * 0.91 : 3.6, r, 13, 8).translate(x, 6.4, z)
  );
  for (const side of [-1, 1]) {
    for (let i = 0; i < 7; i++) {
      const x = side * 6 + i - 3;
      const stream = new T.Mesh(
        new T.CylinderGeometry(0.74, 0.87, 15.3, 7),
        new T.MeshBasicMaterial({
          color: [0x38caf6, 0x86eeff, 0x49dcfe][i % 3],
          opacity: 0.75,
          transparent: true,
          depthWrite: false,
        })
      );
      stream.position.set(x, 7.65, -87 + Math.sqrt(16 * 16 - x * x) + 0.36);
      scene.add(stream);
      curtains.push(stream);
    }
  }

  const rocks = rockGeos.map((g, i) => {
    const obj = new T.Mesh(
      g,
      new T.MeshStandardMaterial({
        color: i % 2 ? 0x64567a : 0x50496c,
        flatShading: true,
        transparent: true,
      })
    );
    scene.add(obj);
    return obj;
  });
  const moss = new T.MeshStandardMaterial({ color: 0x328451, flatShading: true });
  for (const side of [-1, 1])
    for (let i = 0; i < 14; i++) {
      const x = side * (2 + i * 0.81),
        h = 0.4 + 0.37 * (i % 4);
      const leaf = new T.Mesh(new T.IcosahedronGeometry(h, 0), moss);
      leaf.position.set(x, 15.1, -87 + Math.sqrt(256 - x * x) - 0.82);
      scene.add(leaf);
    }
  function sight(a: T.Vector3, b: T.Vector3) {
    pillars.forEach((q, i) => {
      const hidden = crosses(a, b, q.x, q.z, q.r + 0.36);
      rocks[i].material.opacity = hidden ? 0.12 : 1;
      rocks[i].material.depthWrite = !hidden;
    });
    for (const o of curtains)
      if (o.material instanceof T.Material)
        o.material.opacity = crosses(a, b, o.position.x, o.position.z, 2) ? 0.12 : 0.8;
  }
  const lines = new T.InstancedMesh(
    new T.CylinderGeometry(0.06, 0.12, 1, 5),
    new T.MeshBasicMaterial({ color: 0xeaffff }),
    112
  );
  const foam = new T.InstancedMesh(
    new T.IcosahedronGeometry(1, 1),
    new T.MeshBasicMaterial({ color: 0xdffaff }),
    56
  );
  lines.frustumCulled = foam.frustumCulled = false;
  scene.add(lines, foam);
  const tmp = new T.Object3D();
  function update(t: number) {
    for (let i = 0; i < 112; i++) {
      const p = curtains[i % 14].position;
      tmp.position.set(
        p.x + Math.sin(i * 94) * 0.44,
        14.8 - ((i * 2.37 + t * (9 + (i % 4))) % 14.4),
        p.z + 0.78
      );
      tmp.scale.set(1, 0.5 + (i % 5) * 0.48, 1);
      tmp.updateMatrix();
      lines.setMatrixAt(i, tmp.matrix);
      if (i < 56) {
        tmp.position.set(
          p.x + 0.42 * Math.cos(i),
          0.24 + 0.31 * Math.sin(i + t * 3),
          p.z + 0.9 + Math.sin(i * 34) * 1.22
        );
        tmp.scale.setScalar(0.65 + 0.26 * Math.sin(i + t * 4));
        tmp.updateMatrix();
        foam.setMatrixAt(i, tmp.matrix);
      }
    }
    lines.instanceMatrix.needsUpdate = foam.instanceMatrix.needsUpdate = true;
  }
  return { update, sight };
}
export function treasure(scene: T.Scene) {
  const feather = new T.Shape();
  feather.moveTo(-0.46, -0.8);
  feather.lineTo(-0.12, -0.14);
  feather.lineTo(-0.18, 0.16);
  feather.quadraticCurveTo(-0.12, 0.98, 0.61, 1.02);
  feather.lineTo(0.52, 0.27);
  feather.lineTo(0.18, 0.08);
  feather.lineTo(0.44, 0.1);
  feather.quadraticCurveTo(0.18, -0.43, -0.13, -0.39);
  feather.lineTo(-0.38, -0.86);
  const plume = new T.ExtrudeGeometry(feather, {
    depth: 0.09,
    bevelThickness: 0.035,
    bevelSize: 0.045,
    bevelSegments: 1,
  });
  const jewel = new T.OctahedronGeometry(1).scale(0.73, 1.2, 0.73);
  const gold = new T.MeshStandardMaterial({
    color: 0xffb907,
    emissive: 0xad5700,
    flatShading: true,
  });
  const ice = new T.MeshStandardMaterial({
    color: 0x7cffff,
    emissive: 0x126ddb,
    flatShading: true,
  });
  const list: { p: T.Vector3; model: T.Mesh; gem: boolean; wait: number }[] = [];
  function put(x: number, z: number, gem = false, y = terrain(x, z)) {
    const model = new T.Mesh(gem ? jewel : plume, gem ? ice : gold);
    const p = new T.Vector3(x, y + 1.55, z);
    model.position.copy(p);
    scene.add(model);
    list.push({ p, model, gem, wait: 0 });
  }
  treasures(put);
  return list;
}
