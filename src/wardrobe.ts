import * as T from 'three';

const options = {
  hat: ['Penacho', 'Gorra', 'Vaquero', 'Hechicero', 'Copa', 'Boina'],
  feathers: ['Vainilla', 'Menta', 'Arándano', 'Durazno', 'Lavanda'],
  gesture: ['Saludo', 'Baile', 'Aplauso'],
};
const palette = [0xffffff, 0x6cecca, 0x72c8ff, 0xff9566, 0xc399ff];
const headwear = options.hat.map((_, i) => {
  const group = new T.Group();
  function piece(color: number, top: number, bottom: number, h: number, y: number) {
    const m = new T.Mesh(
      new T.CylinderGeometry(top, bottom, h, 16),
      new T.MeshStandardMaterial({ color })
    );
    m.position.y = y;
    group.add(m);
    return m;
  }
  switch (i) {
    case 1:
      piece(0xf1384e, 0.4, 0.81, 0.45, 0.25);
      piece(0xcd1939, 0.59, 0.59, 0.085, 0.09).position.z = 0.63;
      break;
    case 2:
      piece(0x995029, 1.16, 1.12, 0.12, 0.1);
      piece(0xbf6434, 0.53, 0.75, 0.56, 0.4);
      piece(0xffbd44, 0.71, 0.74, 0.13, 0.23);
      break;
    case 3:
      piece(0x532b99, 1.02, 1, 0.1, 0.08);
      piece(0x793cd2, 0, 0.74, 1.12, 0.66);
      piece(0xf89f39, 0.56, 0.68, 0.19, 0.31);
      break;
    case 4:
      piece(0x122039, 0.97, 0.97, 0.12, 0.12);
      piece(0x1e305a, 0.74, 0.65, 0.76, 0.56);
      piece(0xe72759, 0.69, 0.69, 0.16, 0.31);
      break;
    case 5:
      piece(0x134851, 0.75, 0.77, 0.15, 0.1);
      piece(0x17b895, 0.68, 0.86, 0.3, 0.31).rotation.z = 0.2;
      piece(0xffc955, 0.1, 0.1, 0.15, 0.51);
  }
  return group;
});
function dress(body: T.Object3D) {
  const pilot = body.getObjectByName('AlbaPilot') as T.Mesh;
  const hats = headwear.map(group => group.clone());
  hats.forEach(h => {
    h.position.y = 0.27;
    pilot.add(h);
  });
  // Flatten the helmet plume under the brim only on Alba's private geometry.
  const original = pilot.geometry,
    under = original.clone();
  const pos = under.attributes.position;
  for (let i = 0; i < pos.count; i++) if (pos.getY(i) > 0.55) pos.setY(i, 0.55);
  const plumage = [0, 1, 2].map(i => {
    const part = body.getObjectByName('Alba' + i) as T.Mesh;
    const source = part.geometry.attributes.color;
    part.geometry = part.geometry.clone();
    return { source, color: part.geometry.attributes.color };
  });
  const medal = new T.Mesh(
    new T.SphereGeometry(0.18, 12, 10),
    new T.MeshStandardMaterial({ color: 0xffce33, emissive: 0xcb6100 })
  );
  medal.scale.y = 1.32;
  medal.position.set(0, -0.55, 0.75);
  pilot.add(medal);
  return (hat: number, shade: number, solar: boolean) => {
    pilot.geometry = hat ? under : original;
    hats.forEach((h, i) => (h.visible = i === hat));
    medal.visible = solar;
    const tint = new T.Color(palette[shade]);
    for (const { source, color } of plumage) {
      for (let i = 0; i < source.count; i++)
        if (source.getY(i) > 0.8 && source.getZ(i) > 0.5)
          color.setXYZ(
            i,
            source.getX(i) * tint.r,
            source.getY(i) * tint.g,
            source.getZ(i) * tint.b
          );
      color.needsUpdate = true;
    }
  };
}
export function wardrobe(...bodies: T.Object3D[]) {
  const apply = bodies.map(dress);
  const state = { hat: 0, feathers: 0, gesture: 0 };
  let solar = false;
  function refresh() {
    for (const render of apply) render(state.hat, state.feathers, solar);
  }
  for (const key of Object.keys(options) as (keyof typeof options)[]) {
    const button = document.getElementById(key)!;
    const list = options[key];
    try {
      const n = Number(localStorage.getItem('egg-' + key));
      if (Number.isInteger(n) && n >= 0 && n < list.length) state[key] = n;
    } catch {
      /* Storage unavailable, keep the session selection. */
    }
    function label() {
      button.querySelector('strong')!.textContent = list[state[key]] + ' ›';
    }
    label();
    button.onclick = () => {
      state[key] = (state[key] + 1) % list.length;
      label();
      refresh();
      try {
        localStorage.setItem('egg-' + key, String(state[key]));
      } catch {
        /* Storage unavailable, keep the session selection. */
      }
    };
  }
  refresh();
  return {
    unlock(value: boolean) {
      if (solar !== value) {
        solar = value;
        refresh();
      }
    },
    pose(wings: T.Object3D[], t: number) {
      const wave = Math.sin(t * 11);
      wings.forEach((w, i) => {
        const side = i ? 1 : -1;
        w.rotation.z =
          side *
          (state.gesture === 0
            ? i
              ? 0.72 + 0.38 * wave
              : -0.35
            : state.gesture === 1
              ? 0.15 + side * 0.88 * wave
              : 0.2 + 0.7 * wave);
      });
    },
  };
}
