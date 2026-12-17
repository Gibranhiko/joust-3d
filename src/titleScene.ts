import * as T from 'three';
import { rig } from './motion';

// A title-only lookout above the island. Never move simulation objects for the camera.
export function titleScene(scene: T.Scene, models: T.Object3D) {
  const set = new T.Group();
  set.position.set(0, 24, 4);
  const camera = new T.PerspectiveCamera(38, 1, 0.1, 420);
  scene.add(set);
  const hero = models.getObjectByName('Alba')!.clone();
  const pose = rig(hero, 'Alba');
  set.add(hero);
  const wings = [0, 2].map(i => hero.getObjectByName('Alba' + i)!);
  const birds = ['Brisa', 'Brasa', 'Chispa'].map(name => {
    const bird = models.getObjectByName(name)!.clone();
    bird.scale.setScalar(0.55);
    set.add(bird);
    return { bird, wings: [0, 2].map(i => bird.getObjectByName(name + i)!) };
  });
  const turf = new T.Mesh(
    new T.CylinderGeometry(4.1, 4.35, 0.65, 14),
    new T.MeshStandardMaterial({ color: 0x87d956, flatShading: true })
  );
  turf.position.y = -0.34;
  set.add(turf);
  const rock = new T.Mesh(
    new T.CylinderGeometry(4.28, 2.6, 2.8, 14),
    new T.MeshStandardMaterial({ color: 0xab6651, flatShading: true })
  );
  rock.position.y = -2.05;
  set.add(rock);
  const shade = new T.Mesh(
    new T.CircleGeometry(1.28, 24),
    new T.MeshBasicMaterial({ color: 0x194b40, transparent: true, opacity: 0.34 })
  );
  shade.rotation.x = -Math.PI / 2;
  shade.scale.y = 0.65;
  shade.position.y = 0.004;
  set.add(shade);
  // Merge repeated blades and petals into a single instanced mesh.
  const garden = new T.InstancedMesh(
    new T.IcosahedronGeometry(1, 0),
    new T.MeshStandardMaterial({ flatShading: true }),
    220
  );
  const tmp = new T.Object3D();
  let count = 0;
  function leaf(
    x: number,
    y: number,
    z: number,
    w: number,
    h: number,
    angle: number,
    color: number
  ) {
    tmp.position.set(x, y, z);
    tmp.scale.set(w, h, w);
    tmp.rotation.z = angle;
    tmp.updateMatrix();
    garden.setMatrixAt(count, tmp.matrix);
    garden.setColorAt(count++, new T.Color(color));
  }
  for (let i = 0; i < 36; i++) {
    const a = i * 2.4,
      r = 2.15 + (1.6 * (i % 7)) / 7,
      x = Math.sin(a) * r,
      z = Math.cos(a) * r;
    if (Math.abs(x) < 1.6 && z > 0) continue;
    for (let k = -1; k <= 1; k++)
      leaf(
        x - k * 0.14,
        0.11,
        z,
        0.1,
        0.25 + 0.14 * Math.cos(i + k),
        k * 0.65,
        k === 0 ? 0x259767 : 0x5bbc3e
      );
    if (i % 3 === 0) {
      for (let j = 0; j < 5; j++)
        leaf(
          x + 0.125 * Math.sin(j * 1.257),
          0.37 + 0.125 * Math.cos(j * 1.257),
          z,
          0.095,
          0.125,
          -j * 1.257,
          i % 2 ? 0xfffaf1 : 0xff8474
        );
      leaf(x, 0.37, z + 0.07, 0.105, 0.105, 0, 0xffb620);
    }
  }
  garden.count = count;
  set.add(garden);
  const reduced = matchMedia('(prefers-reduced-motion: reduce)');
  return {
    hero,
    position: set.position,
    hide() {
      set.visible = false;
    },
    render(
      renderer: T.WebGLRenderer,
      seconds: number,
      gesture?: (w: T.Object3D[], t: number) => void
    ) {
      set.visible = true;
      const t = reduced.matches ? 0 : seconds;
      const aspect = innerWidth / innerHeight;
      const yaw = 0.09 + 0.09 * Math.sin(t * 0.23);
      const distance = aspect < 1.15 ? Math.max(13, 12 / aspect) : 10.6;
      camera.position.set(
        Math.sin(yaw) * distance,
        27.75 + 0.12 * Math.sin(t * 0.65),
        4 + Math.cos(yaw) * distance
      );
      camera.lookAt(0, 26.2, 4);
      camera.setViewOffset(
        innerWidth,
        innerHeight,
        -innerWidth * (aspect < 1.15 ? 0.245 : 0.19),
        0,
        innerWidth,
        innerHeight
      );
      hero.rotation.y = yaw - 0.45 + 0.16 * Math.sin(t * 0.9);
      hero.position.y = 0.025 * Math.sin(t * 3);
      const salute = Math.pow(Math.max(0, Math.sin(t * 1.05)), 10);
      pose(t, 0, 0, true, 0, salute, false);
      wings.forEach((w, i) => {
        w.position.y = 1.36 + 0.05 * Math.sin(t * 3) + salute * 0.2;
        w.rotation.z = (i ? 1 : -1) * (-0.35 + salute * 0.85);
      });
      gesture?.(wings, t);
      birds.forEach(({ bird, wings }, i) => {
        const angle = t * 0.16 + i * 2.1;
        bird.position.set(
          Math.sin(angle) * 23,
          2.5 + i * 1.6 + Math.sin(t * 1.8 + i),
          -31 + Math.cos(angle) * 8
        );
        bird.rotation.y = Math.atan2(23 * Math.cos(angle), -8 * Math.sin(angle));
        wings.forEach((w, k) => (w.rotation.z = (k ? 1 : -1) * Math.sin(t * 10 + i) * 0.7));
      });
      renderer.render(scene, camera);
    },
  };
}
