/// <reference types="vite/client" />
import * as T from 'three';
import { GLTFLoader } from 'three/examples/jsm/loaders/GLTFLoader.js';
import { mergeGeometries } from 'three/examples/jsm/utils/BufferGeometryUtils.js';
import url from './riders.glb?url&inline';

const el = (id: string) => document.getElementById(id)!;
const V = T.Vector3,
  tau = Math.PI * 2,
  scene = new T.Scene(),
  cam = new T.PerspectiveCamera(64, 1, 0.15, 460);
const renderer = new T.WebGLRenderer({ antialias: true });
document.body.prepend(renderer.domElement);
function resize() {
  renderer.setPixelRatio(Math.min(1.5, devicePixelRatio));
  renderer.setSize(innerWidth, innerHeight);
  cam.aspect = innerWidth / innerHeight;
  cam.updateProjectionMatrix();
}
resize();
window.onresize = resize;
scene.background = new T.Color(0x81d7ff);
scene.fog = new T.FogExp2(0xabe5ff, 0.0062);
const sun = new T.DirectionalLight(0xffefce, 2.15);
sun.position.set(50, 85, 30);
scene.add(sun, new T.HemisphereLight(0xfffaff, 0xd3c5ff, 1.8));
let seed = 412;
function rand() {
  seed = (seed * 16807) % 2147483647;
  return seed / 2147483647;
}
const chunks: T.BufferGeometry[] = [];
function piece(g: T.BufferGeometry, x: number, y: number, z: number, color: number) {
  const geo = g.index ? g.toNonIndexed() : g;
  geo.translate(x, y, z);
  geo.deleteAttribute('uv');
  const c = new T.Color(color),
    a = new Float32Array(geo.attributes.position.count * 3);
  for (let i = 0; i < a.length; i += 3) c.toArray(a, i);
  geo.setAttribute('color', new T.BufferAttribute(a, 3));
  chunks.push(geo);
}
function cone(x: number, y: number, z: number, r: number, t: number, h: number, c: number, n = 10) {
  piece(new T.CylinderGeometry(t, r, h, n), x, y, z, c);
}
const floating: T.Mesh<T.BufferGeometry, T.MeshStandardMaterial>[] = [];
const pads: { x: number; y: number; z: number; r: number }[] = [];
function island(x: number, y: number, z: number, r: number) {
  const start = chunks.length;
  pads.push({ x, y, z, r });
  const h = Math.min(9, r * 0.56);
  cone(x, y - h * 0.64, z, r * 0.56, r, h, 0x785370, 32);
  cone(x, y - h * 0.17, z, r * 0.98, r, h * 0.24, 0xb26e46, 32);
  cone(x, y - h * 0.05, z, r, r, h * 0.1, y ? 0xa3dd48 : 0x74cf69, 32);
  for (let i = 0; i < (y ? 6 : 42); i++) {
    const a = i * 2.4,
      u = x + Math.cos(a) * r * 0.81,
      w = z + Math.sin(a) * r * 0.81;
    cone(u, y - h * 0.68, w, 0.2, h * 0.86, h * (0.8 + rand()), 0x614c69, 6);
  }
  if (y) {
    const m = new T.Mesh(
      mergeGeometries(chunks.splice(start)),
      new T.MeshStandardMaterial({ vertexColors: true, flatShading: true, transparent: true })
    );
    floating.push(m);
    scene.add(m);
  }
}
island(0, 0, 0, 90);
for (let i = 0; i < 16; i++) {
  const a = (i * tau) / 16,
    d = i % 2 ? 63 : 33;
  island(Math.sin(a) * d, i % 2 ? 8 : 16 + (i % 8) * 2, Math.cos(a) * d, i % 2 ? 11 : 9);
}
for (let i = 0; i < 115; i++) {
  const a = rand() * tau,
    r = 12 + rand() * 75,
    x = Math.sin(a) * r,
    z = Math.cos(a) * r;
  const h = r > 70 ? 2 + rand() * 5 : 0.25 + rand() * 0.55;
  cone(x, h * 0.36, z, h * 0.105, h * 0.09, h * 0.72, 0x944542);
  for (let j = 0; j < 3; j++)
    cone(
      x,
      h * (0.68 + 0.28 * j),
      z,
      h * (0.51 - j * 0.085),
      0,
      h * 0.92,
      [0x167570, 0x129d71, 0x41be68][j],
      7
    );
}
for (let i = 0; i < 100; i++) {
  const a = i * 2.4,
    d = 110 + rand() * 100;
  piece(
    new T.IcosahedronGeometry(1, 1).scale(19, 7, 11),
    Math.sin(a) * d,
    rand() * 35 - 15,
    Math.cos(a) * d,
    0xffffff
  );
}
for (const pad of pads) {
  const { x, y, z, r } = pad;
  for (let j = 0; j < 16; j++) {
    const a = (j * tau) / 16;
    cone(
      x + Math.sin(a) * (y ? r * 0.88 : 10),
      y + 0.04,
      z + Math.cos(a) * (y ? r * 0.88 : 10),
      0.68,
      0.65,
      0.08,
      0xffdd83,
      6
    );
  }
}
scene.add(
  new T.Mesh(
    mergeGeometries(chunks),
    new T.MeshStandardMaterial({ vertexColors: true, flatShading: true })
  )
);
chunks.length = 0;
const names = ['Brisa', 'Brasa', 'Chispa'],
  colors = [0x19efbf, 0xff6033, 0xab71ff],
  powers = ['Tornado', 'Meteorito', 'Dash'];
const models = (await new GLTFLoader().loadAsync(url)).scene;
models.traverse(o => {
  if (o instanceof T.Mesh)
    o.material = new T.MeshStandardMaterial({
      vertexColors: true,
      color: new T.Color(1.5, 1.5, 1.5),
      roughness: 0.7,
    });
});
function mesh(g: T.BufferGeometry, c: number) {
  const m = new T.Mesh(g, new T.MeshStandardMaterial({ color: c }));
  scene.add(m);
  return m;
}
function rider(name: string, i: number) {
  const type = i % 3,
    n = names[type],
    body = models.getObjectByName(n)!.clone();
  body.scale.setScalar(0.78);
  scene.add(body);
  const wings = [0, 2].map(k => {
    const wing = body.getObjectByName(n + k)!,
      pivot = new T.Group();
    pivot.position.set(k ? 0.94 : -0.94, 1.37, 0);
    wing.position.sub(pivot.position);
    pivot.add(wing);
    body.add(pivot);
    return pivot;
  });
  const crown = new T.Group();
  scene.add(crown);
  for (let j = 0; j < 6; j++) {
    const tooth = mesh(new T.ConeGeometry(0.34, 0.79, 5), 0xffb000);
    tooth.position.set(0.46 * Math.cos((j * tau) / 6), 0, 0.46 * Math.sin((j * tau) / 6));
    crown.add(tooth);
  }
  const shadow = new T.Mesh(
    new T.CircleGeometry(1.15, 20),
    new T.MeshBasicMaterial({ color: 0x183557, transparent: true, opacity: 0.38 })
  );
  shadow.rotation.x = -Math.PI / 2;
  scene.add(shadow);
  return {
    name,
    i,
    type,
    body,
    wings,
    crown,
    shadow,
    p: body.position,
    v: new V(),
    score: 0,
    energy: 100,
    power: -1,
    cd: 0,
    dead: 0,
    safe: 0,
    ground: true,
    dive: false,
    meteor: false,
    dash: 0,
    think: 0,
    target: 0,
  };
}
const players = [
    'Tú',
    'Cobre',
    'Volt',
    'Menta',
    'Fénix',
    'Lila',
    'Pico',
    'Sol',
    'Nube',
    'Kiwi',
  ].map(rider),
  me = players[0];
type Rider = typeof me;
const eggs: { obj: T.Mesh; type: number; life: number; vy: number }[] = [],
  effects: { obj: T.Mesh; life: number; r: number }[] = [];
function floor(p: T.Vector3, y = p.y) {
  let h = 0;
  for (const a of pads)
    if (a.y <= y + 0.01 && a.y > h && Math.hypot(a.x - p.x, a.z - p.z) < a.r) h = a.y;
  return h;
}
function drop(p: T.Vector3, type: number) {
  const obj = mesh(new T.SphereGeometry(0.85, 14, 12), colors[type]);
  obj.scale.y = 1.35;
  obj.position.copy(p);
  obj.position.y += 1.25;
  eggs.push({ obj, type, life: 19, vy: 3 });
}
function burst(p: T.Vector3, c: number, r = 3) {
  const obj = mesh(new T.TorusGeometry(1, 0.052, 6, 30), c);
  obj.rotation.x = Math.PI / 2;
  obj.position.copy(p);
  obj.position.y += 0.6;
  effects.push({ obj, life: 0.38, r });
}
function dispose(o: T.Mesh) {
  scene.remove(o);
  o.geometry.dispose();
  if (!Array.isArray(o.material)) o.material.dispose();
}
let pitch = 0.38,
  yaw = 0,
  time = 300,
  mode = 'start',
  notice = 0,
  leader = me;
const keys = new Set<string>();
let audio: AudioContext;
function beep(hz: number) {
  if (!audio) return;
  const o = audio.createOscillator(),
    g = audio.createGain();
  o.frequency.value = hz;
  o.connect(g);
  g.connect(audio.destination);
  g.gain.value = 0.07;
  g.gain.exponentialRampToValueAtTime(0.001, audio.currentTime + 0.18);
  o.start();
  o.stop(audio.currentTime + 0.2);
}
function tip(t: string) {
  el('tip').textContent = t;
  notice = 2;
  beep(530);
}
function spawn(a: Rider, initial = false) {
  const angle = initial ? (a.i * tau) / 10 : rand() * tau,
    d = initial ? 22 : 48;
  a.p.set(Math.sin(angle) * d, 0, Math.cos(angle) * d);
  a.v.setScalar(0);
  Object.assign(a, {
    dead: 0,
    safe: initial ? 0 : 2,
    energy: 100,
    cd: 0,
    power: -1,
    ground: true,
    dive: false,
    meteor: false,
    dash: 0,
    think: 0,
  });
  if (a === me) {
    yaw = angle;
    pitch = 0.38;
  }
}
function reset() {
  time = 300;
  leader = me;
  notice = 0;
  el('tip').textContent = '';
  for (const e of [...eggs, ...effects]) dispose(e.obj);
  eggs.length = effects.length = 0;
  players.forEach(a => {
    spawn(a, true);
    a.score = 0;
  });
  pads.slice(1).forEach((p, i) => drop(new V(p.x, p.y, p.z), i % 3));
  drop(new V(0, 0, 13), 2);
}
function kill(a: Rider, b: Rider) {
  if (b.dead || b.safe > 0) return;
  const points = b === leader && b.score > 0 ? 20 : 10;
  a.score += points;
  b.dead = 2.4;
  drop(b.p, b.power < 0 ? b.type : b.power);
  burst(b.p, 0xffbd27);
  if (a === me) tip('+' + points + ' · Derribaste a ' + b.name);
  if (b === me) tip(a.name + ' te derribó · Regresas en 2 s');
}
function power(a: Rider, dir: T.Vector3) {
  if (a.cd > 0 || a.power < 0 || a.dead) return;
  if (a.power === 0) {
    a.v.y = 33;
    a.energy = 100;
    a.dive = false;
    a.ground = false;
  }
  if (a.power === 1) {
    if (a.ground) {
      if (a === me) tip('Despega antes de usar Meteorito');
      return;
    }
    a.meteor = true;
    a.dive = true;
    a.v.y = -49;
  }
  if (a.power === 2) {
    a.dash = 0.27;
    a.v.copy(dir).multiplyScalar(52);
    a.v.y = 3;
  }
  a.cd = 4;
  burst(a.p, colors[a.power]);
  if (a === me) beep(820);
}

function move(a: Rider, dt: number) {
  if (a.dead) {
    a.dead -= dt;
    if (a.dead <= 0) spawn(a);
    return;
  }
  const { v, p } = a,
    dir = new V();
  a.safe = Math.max(0, a.safe - dt);
  a.cd = Math.max(0, a.cd - dt);
  a.dash = Math.max(0, a.dash - dt);
  let flap: boolean, dive: boolean, use: boolean;
  if (a === me) {
    const key = (k: string) => Number(keys.has(k));
    yaw -= (key('KeyE') - key('KeyQ')) * dt * 2.6;
    dir
      .set(key('KeyD') - key('KeyA'), 0, key('KeyS') - key('KeyW'))
      .normalize()
      .applyAxisAngle(new V(0, 1, 0), yaw);
    flap = keys.has('Space');
    dive = keys.has('ShiftLeft') || keys.has('ShiftRight');
    use = keys.delete('KeyF');
  } else {
    a.think -= dt;
    if (a.think <= 0 || players[a.target].dead) {
      let best = Infinity;
      for (const b of players) {
        if (a === b || b.dead || b.safe) continue;
        const cost =
          p.distanceTo(b.p) * (0.7 + rand() * 0.6) * (b === leader && b.score > 0 ? 0.66 : 1);
        if (cost < best) {
          best = cost;
          a.target = b.i;
        }
      }
      a.think = 0.6 + rand();
    }
    const b = players[a.target];
    let goal = b.p,
      collect = false,
      reach = a.power < 0 ? 24 : 9;
    for (const e of eggs) {
      const d = p.distanceTo(e.obj.position);
      if (d < reach) {
        reach = d;
        goal = e.obj.position;
        collect = true;
      }
    }
    dir.subVectors(goal, p);
    const dy = dir.y;
    dir.y = 0;
    const dist = dir.length();
    if (!collect) dir.addScaledVector(b.v, 0.13).setY(0);
    dir.normalize();
    flap = dy > (collect ? 1 : -4) && a.energy > (a.ground ? 65 : 5) && dist < 35;
    dive = dist < 3.4 && dy < -2;
    use =
      !collect &&
      ((a.power === 0 && dy > 0) ||
        (a.power === 1 && dive) ||
        (a.power === 2 && dist > 8 && dist < 20));
  }
  if (use) power(a, dir.lengthSq() ? dir : new V(-Math.sin(yaw), 0, -Math.cos(yaw)));
  const speed = a === me ? 15 : 10.5;
  if (!a.dash) {
    v.x += (dir.x * speed - v.x) * Math.min(1, dt * 8);
    v.z += (dir.z * speed - v.z) * Math.min(1, dt * 8);
    if (dive && !a.ground) a.dive = true;
    if (flap && !dive && !a.meteor && a.energy > 0) {
      a.dive = false;
      v.y = Math.min(Math.max(v.y, 14), v.y + dt * 54);
      a.energy = Math.max(0, a.energy - dt * 24);
    } else if (a.dive) v.y = a.meteor ? -49 : -32;
    else v.y = Math.max(-8, v.y - dt * 21);
  }
  const prev = p.y;
  p.addScaledVector(v, dt);
  const dist = Math.hypot(p.x, p.z);
  if (dist > 88) {
    p.x *= 88 / dist;
    p.z *= 88 / dist;
  }
  if (p.y > 50) {
    p.y = 50;
    v.y = 0;
  }
  const h = floor(p, prev);
  a.ground = p.y <= h && v.y <= 0;
  if (a.ground) {
    p.y = h;
    v.y = 0;
    a.energy = Math.min(100, a.energy + dt * 85);
    if (a.meteor) {
      burst(p, 0xff5312, 8);
      for (const b of players) if (b !== a && p.distanceTo(b.p) < 8) kill(a, b);
    }
    a.meteor = false;
    a.dive = false;
  }
  if (dir.lengthSq()) a.body.rotation.y = Math.atan2(dir.x, dir.z);
  a.body.rotation.x = a.dive ? 0.48 : 0;
}
function step(dt: number) {
  time -= dt;
  notice -= dt;
  if (notice < 0) el('tip').textContent = '';
  for (const a of players) move(a, dt);
  for (const a of players)
    for (const b of players) {
      if (a.i >= b.i || a.dead || b.dead || a.safe || b.safe) continue;
      const top = a.p.y > b.p.y ? a : b,
        low = top === a ? b : a;
      const d = Math.hypot(a.p.x - b.p.x, a.p.z - b.p.z),
        dy = top.p.y - low.p.y;
      if (d > 2.24 || dy > 3.05) continue;
      if (dy > 0.7) {
        kill(top, low);
        if (!top.meteor) {
          top.v.y = 13;
          top.dive = false;
          top.energy = Math.min(100, top.energy + 24);
        }
      } else {
        const push = a.p
          .clone()
          .sub(b.p)
          .setY(0)
          .normalize()
          .multiplyScalar((2.26 - d) * 0.5);
        a.p.add(push);
        b.p.sub(push);
      }
    }
  for (let i = eggs.length - 1; i >= 0; i--) {
    const e = eggs[i],
      p = e.obj.position;
    e.life -= dt;
    e.vy -= dt * 23;
    p.y = Math.max(floor(p, p.y - 1.1) + 1.1, p.y + e.vy * dt);
    const a = players.find(
      b => !b.dead && Math.hypot(b.p.x - p.x, b.p.y + 1.25 - p.y, b.p.z - p.z) < 2.35
    );
    if (a) {
      a.power = e.type;
      a.cd = 0;
      a.score += 5;
      burst(p, colors[e.type]);
      if (a === me) tip('+5 · ' + powers[e.type] + ' · Pulsa F');
    }
    if (a || e.life <= 0) {
      dispose(e.obj);
      eggs.splice(i, 1);
    }
  }
  for (let i = effects.length - 1; i >= 0; i--) {
    const e = effects[i];
    e.life -= dt;
    e.obj.scale.setScalar(0.25 + e.r * (1 - e.life / 0.38));
    if (e.life <= 0) {
      dispose(e.obj);
      effects.splice(i, 1);
    }
  }
  leader = players.reduce((a, b) => (b.score > a.score ? b : a));
  if (time <= 0) {
    time = 0;
    pause(true);
  }
}
const radar = el('radar') as HTMLCanvasElement,
  ctx = radar.getContext('2d')!;
function ranking(full = false) {
  const sorted = [...players].sort((a, b) => b.score - a.score);
  return sorted
    .map((a, i) =>
      full || i < 3 || a === me
        ? '<div style="color:' +
          (a === me ? '#61ffca' : 'white') +
          '"><span>' +
          a.score +
          '</span>' +
          (i + 1) +
          '. ' +
          a.name +
          '</div>'
        : ''
    )
    .join('');
}
function draw(t: number) {
  for (const a of players) {
    const { p, body } = a;
    body.visible = !a.dead && (!a.safe || Math.sin(t * 20) > -0.35);
    a.wings.forEach(
      (w, i) =>
        (w.rotation.z = (i ? 1 : -1) * Math.sin(t * (a.ground ? 4 : 16)) * (a.ground ? 0.12 : 0.58))
    );
    a.crown.visible = a === leader && a.score > 0 && !a.dead;
    a.crown.position.copy(p);
    a.crown.position.y += 4.6;
    a.shadow.visible = !a.dead;
    a.shadow.position.set(p.x, floor(p) + 0.12, p.z);
  }
  const p = me.p;
  cam.position.set(
    p.x + Math.sin(yaw) * 10,
    p.y + 1.1 + 15 * Math.tan(pitch),
    p.z + Math.cos(yaw) * 10
  );
  cam.lookAt(p.x - Math.sin(yaw) * 5, p.y + 1.1, p.z - Math.cos(yaw) * 5);
  floating.forEach((m, i) => {
    const a = pads[i + 1],
      dx = a.x - p.x,
      dz = a.z - p.z;
    const t = T.MathUtils.clamp((dx * Math.sin(yaw) + dz * Math.cos(yaw)) / 10, 0, 1);
    const blocked =
      p.y < a.y &&
      cam.position.y > a.y - a.r * 0.93 &&
      Math.hypot(dx - 10 * t * Math.sin(yaw), dz - 10 * t * Math.cos(yaw)) < a.r + 1.5;
    m.material.opacity = blocked ? 0.14 : 1;
    m.material.depthWrite = !blocked;
  });
  renderer.render(scene, cam);
  const secs = Math.ceil(time);
  el('clock').textContent = Math.floor(secs / 60) + ':' + String(secs % 60).padStart(2, '0');
  el('energy').style.width = me.energy + '%';
  el('power').textContent =
    (me.power < 0
      ? 'Come un huevo para ganar un poder'
      : powers[me.power] + (me.cd ? ' · ' + me.cd.toFixed(1) + ' s' : ' · F listo')) +
    '    |    ' +
    Math.round(p.y) +
    ' m';
  el('board').innerHTML = '<small>CLASIFICACIÓN</small>' + ranking(mode !== 'play');
  ctx.clearRect(0, 0, 152, 152);
  ctx.save();
  ctx.translate(76, 76);
  ctx.rotate(yaw);
  function dot(x: number, z: number, r: number, c: string) {
    ctx.beginPath();
    ctx.arc(x * 0.82, z * 0.82, r, 0, tau);
    ctx.fillStyle = c;
    ctx.fill();
  }
  for (const a of pads.slice(1)) dot(a.x, a.z, a.r * 0.82, '#ffffff33');
  for (const e of eggs) dot(e.obj.position.x, e.obj.position.z, 2, '#8df9fa');
  for (const a of players)
    if (!a.dead && a !== me) dot(a.p.x, a.p.z, 3, a === leader ? 'gold' : '#ff7860');
  dot(p.x, p.z, 5, 'white');
  ctx.restore();
}
function pause(end = false) {
  mode = end ? 'end' : 'pause';
  keys.clear();
  document.exitPointerLock?.();
  el('cover').hidden = false;
  el('title').textContent = end
    ? me.score === leader.score
      ? '¡VICTORIA!'
      : 'FIN DE RONDA'
    : 'PAUSA';
  el('info').textContent =
    'Líder · ' + leader.name + ' (' + leader.score + ')    /    Tus puntos · ' + me.score;
  el('play').textContent = end ? 'OTRA PARTIDA' : 'CONTINUAR';
}
el('play').onclick = () => {
  if (mode === 'end') reset();
  audio ??= new AudioContext();
  void audio.resume();
  mode = 'play';
  el('cover').hidden = true;
  renderer.domElement.requestPointerLock?.()?.catch(() => {});
};
window.onkeydown = e => {
  if (e.repeat) return;
  if (e.code === 'KeyP' && mode === 'play') pause();
  else if (mode === 'play') keys.add(e.code);
  else if (e.code === 'Enter') el('play').click();
};
window.onkeyup = e => keys.delete(e.code);
window.onblur = () => {
  if (mode === 'play') pause();
};
window.onmousemove = e => {
  if (mode === 'play' && (document.pointerLockElement || e.buttons)) {
    yaw -= e.movementX * 0.003;
    pitch = T.MathUtils.clamp(pitch + e.movementY * 0.002, -0.06, 0.85);
  }
};
renderer.domElement.onclick = () => {
  if (mode === 'play') renderer.domElement.requestPointerLock?.()?.catch(() => {});
};
reset();
let last = performance.now();
function frame(now: number) {
  let dt = Math.min(0.1, (now - last) / 1000);
  last = now;
  while (mode === 'play' && dt > 0) {
    const part = Math.min(dt, 1 / 90);
    step(part);
    dt -= part;
  }
  draw(now / 1000);
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);
