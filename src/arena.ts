/// <reference types="vite/client" />
import { roomTags } from './roomTags';
import { rooms } from './rooms';
import { wardrobe } from './wardrobe';
import { relics } from './secrets';
import { DiveGuide } from './core/targeting';
import { FollowCamera } from './followCamera';
import { titleScene } from './titleScene';
import { createMenus } from './menus';
import { badge, decorations, drawBadge } from './powerArt';
import { wake, mix, sound } from './sound';
import { sparks } from './sparks';
import { rig } from './motion';
import { valley, treasure } from './valley';
import { terrain, pads, radius, blocked, walls, floor } from './core/island';
import { poofs } from './poof';
import { livingEgg } from './escape';
import { randomId } from './profile';
import { standings, goals, duration, collection } from './core/adventure';
import { managingProgress, recordResult, hasPlayed, discovered } from './progressMenu';
import { comboMultiplier, resolveContact, resolveShock, stompPoints } from './core/combat';
import {
  ability,
  contact,
  cooldown,
  drain,
  egg,
  movement,
  points as rewards,
} from './core/balance';
import { createRandom, scenerySeed, simulationSeed } from './core/random';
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
const scenery = createRandom(scenerySeed);
const rand = createRandom(simulationSeed);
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
const edgeLimit = radius - 2;
const floating: T.Mesh<T.BufferGeometry, T.MeshStandardMaterial>[] = [];
function island(x: number, y: number, z: number, r: number) {
  const start = chunks.length;

  const h = y ? 3.5 : 9;
  cone(x, y - h * 0.64, z, r * 0.56, r, h, 0x785370, 32);
  cone(x, y - h * 0.17, z, r * 0.98, r, h * 0.24, 0xb26e46, 32);
  cone(x, y - h * 0.05, z, r, r, h * 0.1, y ? 0xa3dd48 : 0x74cf69, 32);
  for (let i = 0; i < (y ? 6 : 42); i++) {
    const a = i * 2.4,
      u = x + Math.cos(a) * r * 0.81,
      w = z + Math.sin(a) * r * 0.81;
    cone(u, y - h * 0.68, w, 0.2, h * 0.51, h * (0.48 + scenery() * 0.4), 0x614c69, 6);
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
for (const { x, y, z, r } of pads) island(x, y, z, r);
const world = valley(scene),
  items = treasure(scene);
const secrets = relics(scene, pads);
for (let i = 0; i < 185; i++) {
  const a = scenery() * tau,
    r = 13 + scenery() * 94,
    x = Math.sin(a) * r,
    z = Math.cos(a) * r;

  if ((z < -52 && Math.abs(x) < 23) || items.some(o => Math.hypot(o.p.x - x, o.p.z - z) < 3.2))
    continue;
  const base = terrain(x, z);
  const h = r > 70 ? 2 + scenery() * 5 : 0.25 + scenery() * 0.55;
  cone(x, base + h * 0.36, z, h * 0.105, h * 0.09, h * 0.72, 0x944542);
  for (let j = 0; j < 3; j++)
    cone(
      x,
      base + h * (0.68 + 0.28 * j),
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
    d = 137 + scenery() * 100;
  piece(
    new T.IcosahedronGeometry(1, 1).scale(19, 7, 11),
    Math.sin(a) * d,
    scenery() * 35 - 15,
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

function warningRing() {
  const group = new T.Group();
  for (const radius of [ability.shockRadius, ability.pushRadius]) {
    const ring = new T.Mesh(
      new T.RingGeometry(radius - 0.17, radius, 48),
      new T.MeshBasicMaterial({
        color: radius === ability.shockRadius ? 0xff2835 : 0xffad28,
        transparent: true,
        opacity: 0.9,
        side: T.DoubleSide,
      })
    );
    ring.rotation.x = -Math.PI / 2;
    group.add(ring);
  }
  scene.add(group);
  return group;
}
function rider(name: string, i: number) {
  const type = i % 3,
    n = i === 0 ? 'Alba' : names[type],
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
  crown.scale.setScalar(0.72);
  const star = new T.Shape();
  for (let i = 0; i < 10; i++) {
    const a = (i * Math.PI) / 5 + Math.PI / 2,
      r = i % 2 ? 0.24 : 0.52;
    star.lineTo(r * Math.cos(a), r * Math.sin(a));
  }
  const emblem = new T.Mesh(
    new T.ShapeGeometry(star),
    new T.MeshBasicMaterial({ color: 0xffed51, side: T.DoubleSide })
  );
  emblem.position.y = 0.89;
  crown.add(emblem);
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
    previous: new V(),
    ignore: new Float64Array(8),
    danger: warningRing(),
    wings,
    pose: rig(body, n),
    stride: 0,
    tuck: 0,
    combo: 0,
    celebrate: 0,
    art: decorations(body),
    crown,
    shadow,
    p: body.position,
    v: new V(),
    score: 0,
    energy: 100,
    power: -1,
    pending: -1,
    tornado: 0,
    cd: 0,
    changed: -1,
    reborn: -1,
    dead: 0,
    safe: 0,
    ground: true,
    dive: false,
    meteor: false,
    dash: 0,
    think: 0,
    target: 0,
    aim: new V(),
    rest: 0,
    landing: 0,
  };
}
const players = ['Tú', 'Cobre', 'Volt', 'Menta', 'Fénix', 'Lila', 'Pico', 'Sol'].map(rider),
  me = players[0];
type Rider = typeof me;

const stats = {
  kills: 0,
  falls: 0,
  eggs: 0,
  best: 0,
  height: 0,
  uses: 0,
  plumes: 0,
  crystals: 0,
  explore: 0,
  escaped: 0,
  caught: 0,
};
let reward = 0,
  shiftGround = false,
  finishTime = 0;
const absorbs: { obj: T.Mesh; to: Rider; from: T.Vector3; age: number }[] = [];
function active(a: Rider) {
  return a.meteor || a.dash > 0 || a.tornado > 0;
}
function equip(a: Rider, id: number) {
  a.power = id;
  a.pending = -1;
  a.cd = 0;
  if (a === me && id >= 0) {
    flash('badge');
  }
}
function pickup(a: Rider, id: number) {
  if (active(a)) a.pending = id;
  else equip(a, id);

  a.score += rewards.egg;
  a.celebrate = 0.34;
  if (a === me) {
    stats.eggs++;
    sound('pickup', id);
    if (!reward && drama < 0.37) {
      reward = 0.76;
      flash('reward');
    }
    burst(a.p, colors[id], 2.5);
  }
  if (a === me) tip('+' + rewards.egg + ' · ' + (a.pending >= 0 ? 'Después · ' : '') + powers[id]);
}

const dust = sparks(scene),
  smoke = poofs(scene);
let visualTime = 0;
const swapAt = 0.1;
let drama = 0,
  beatAge = 1,
  simTime = 0,
  warning = 0;
const eggs: {
    obj: T.Mesh;
    type: number;
    life: number;
    vy: number;
    vx: number;
    vz: number;
    owner?: Rider;
    age: number;
    buffered: number;
    jump: number;
    grounded: boolean;
    urgent: boolean;
    pose?: ReturnType<typeof livingEgg>;
    lock: number;
    bounces: number;
  }[] = [],
  effects: { obj: T.Mesh; life: number; r: number }[] = [];
function drop(p: T.Vector3, type: number, source?: Rider, owner?: Rider) {
  const obj = mesh(new T.SphereGeometry(0.85, 14, 12), colors[type]);
  obj.scale.y = 1.35;
  if (owner !== me) obj.add(badge(type));
  obj.visible = !owner;
  obj.position.copy(p);
  obj.position.y += 1.25;

  let heading = 0;
  if (source) {
    const d = source.v;
    heading =
      (Math.hypot(p.x, p.z) > 78
        ? Math.atan2(-p.z, -p.x)
        : Math.hypot(d.x, d.z) > 1
          ? Math.atan2(d.z, d.x)
          : Math.atan2(p.z - source.p.z, p.x - source.p.x)) +
      (rand() - 0.5) * 1.45;
    dust.emit(obj.position, colors[type], 18, 6, 0.52);
    dust.emit(obj.position, 0xfff7ce, 12, 7, 0.85, 1);
    if (owner) dust.emit(obj.position, colors[owner.type], 10, 6, 0.85, 1);
  }
  const speed = source ? egg.launchSpeed + rand() * egg.launchSpread : 0;
  eggs.push({
    obj,
    type,
    life: 19,
    owner,
    age: -1,
    buffered: 0,
    jump: 0,
    grounded: false,
    urgent: false,
    pose: owner ? livingEgg(obj, owner === me) : undefined,
    vy: source ? egg.launchVy + rand() * egg.launchVySpread : 0,
    vx: speed * Math.cos(heading),
    vz: speed * Math.sin(heading),
    lock: source ? egg.protectedSeconds : 0,
    bounces: source ? 2 : 0,
  });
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
const guide = new DiveGuide();
const guidance = el('guidance') as HTMLInputElement;
let lastCue = -1;
const follow = new FollowCamera();
const autoCamera = el('autoCamera') as HTMLInputElement;
const travel = new V();
let elapsed = 0,
  revision = 0,
  savedAt = 0,
  savedPlumes = 0,
  sessionDiscoveries = 0,
  closing = false,
  tutorial = false;
const completed = new Set<string>();
let lastScores = players.map(() => 0);
let table = standings(lastScores);
let leader: Rider | undefined;
let hintText = '',
  hintKey = '';
let mode = 'start',
  notice = 0;
const keys = new Set<string>();

const pad = { x: 0, z: 0, turn: 0, look: 0, thrust: 0, dive: false, active: false };
let suppressFlap = false,
  suppressDive = false;
let buttons = 0;
function recenter() {
  follow.recenter(Math.PI + me.body.rotation.y);
}
function cameraInput(dt: number) {
  const key = (code: string) => Number(keys.has(code));
  const x = key('KeyD') - key('KeyA') + pad.x;
  const z = key('KeyS') - key('KeyW') + pad.z;
  follow.look(-(key('KeyE') - key('KeyQ') + pad.turn) * dt * 2.6, pad.look * dt * 1.65);
  const escape = me.dead ? eggs.find(e => e.owner === me) : undefined;
  const moving = escape
    ? escape.age >= 0 && escape.bounces === 0 && Math.hypot(escape.vx, escape.vz) > 1
    : !me.dash && !me.meteor && Math.hypot(me.v.x, me.v.z) > 1;
  follow.steer(dt, x, z, moving, autoCamera.checked);
  const sin = Math.sin(follow.movementYaw),
    cos = Math.cos(follow.movementYaw);
  travel.set(x * cos + z * sin, 0, z * cos - x * sin).clampLength(0, 1);
}
function stick(g: Gamepad | undefined, i: number) {
  const x = g?.axes[i] ?? 0,
    y = g?.axes[i + 1] ?? 0,
    len = Math.hypot(x, y);
  const k = len < 0.16 ? 0 : Math.min(1, (len - 0.16) / 0.84) / len;
  return [x * k, y * k];
}
function poll() {
  if (closing) return;
  const g = Array.from(navigator.getGamepads?.() ?? []).find(
    (g): g is Gamepad => !!g?.connected && g.mapping === 'standard'
  );
  const now = g?.buttons.reduce((m, b, i) => (b.pressed ? m | (1 << i) : m), 0) ?? 0;
  if (!(now & 1)) suppressFlap = false;
  if (!(now & 2)) suppressDive = false;
  const pressed = now & ~buttons;
  buttons = now;
  if (pad.active !== !!g) {
    if (!g && mode === 'play') pause();
    pad.active = !!g;
    menus.device(!!g);
  }
  [pad.x, pad.z] = stick(g, 0);
  [pad.turn, pad.look] = stick(g, 2);
  pad.thrust = g?.buttons[7]?.value ?? 0;
  pad.dive = (!suppressDive && !!(now & 2)) || (g?.buttons[6]?.value ?? 0) > 0.25;
  if (!document.hasFocus() || managingProgress()) return;
  if (mode !== 'play') {
    if (mode === 'end' && finishTime < 0.4) return;
    menus.gamepad(pad.x, pad.z, now, pressed);
    return;
  }
  if (pressed & 512) {
    pause();
    return;
  }
  if (pressed & 1) keys.add(me.dead ? 'hop' : 'flap');
  if (!me.dead && pressed & 4) keys.add('KeyF');
  if (pressed & 8) gesture();
  if (pressed & 2048) recenter();
}

function flash(id: string) {
  const item = el(id);
  item.classList.remove('pulse');
  void item.offsetWidth;
  item.classList.add('pulse');
}
function deny(text: string) {
  tip(text);
  notice = 0.58;
  if (warning <= 0) {
    flash('item');
    sound(me.power < 0 ? 'empty' : 'deny');
    warning = 0.25;
  }
}
function ready() {
  if (el('tip').textContent === 'Poder recargando') tip('');
  flash('badge');
  sound('ready', me.power);
}
function tip(t: string) {
  el('tip').textContent = t;
  notice = 2;
}
function spawn(a: Rider, initial = false) {
  const angle = initial ? (a.i * tau) / players.length : rand() * tau,
    d = initial ? 22 : 48;
  a.p.set(Math.sin(angle) * d, 0, Math.cos(angle) * d);
  a.changed = a.reborn = -1;
  a.v.setScalar(0);
  a.ignore.fill(0);
  a.previous.copy(a.p);
  a.body.rotation.set(0, angle + Math.PI, 0);
  a.body.scale.setScalar(0.78);
  a.stride = a.tuck = a.combo = a.celebrate = 0;
  Object.assign(a, {
    dead: 0,
    safe: initial ? 0 : egg.rebornProtection,
    energy: 100,
    cd: 0,
    power: -1,
    pending: -1,
    tornado: 0,
    ground: true,
    dive: false,
    meteor: false,
    dash: 0,
    think: 0,
    rest: 0,
    landing: 0,
  });
  if (a === me) {
    beatAge = 1;
    keys.delete('flap');
    keys.delete('hop');
    if (initial) follow.reset(angle);
  }
}
let roundId: string;
function reset() {
  tags.clear();
  players.forEach((a, i) => (a.name = originalNames[i]));
  el('party').textContent = '';
  roundId = randomId();
  guide.reset();
  lastCue = -1;
  elapsed = revision = savedAt = savedPlumes = sessionDiscoveries = 0;
  completed.clear();
  hintText = hintKey = '';
  gestureEnd = 0;
  for (const item of items) {
    item.wait = 0;
    item.model.visible = true;
  }
  el('points').textContent = '';
  el('combo').textContent = '';
  document.querySelectorAll('.pulse').forEach(item => item.classList.remove('pulse'));
  Object.assign(stats, {
    kills: 0,
    falls: 0,
    eggs: 0,
    best: 0,
    height: 0,
    uses: 0,
    plumes: 0,
    crystals: 0,
    explore: 0,
    escaped: 0,
    caught: 0,
  });
  shiftGround = false;
  reward = finishTime = 0;
  keys.clear();
  for (const e of absorbs) dispose(e.obj);
  absorbs.length = 0;
  cam.fov = 64;
  cam.updateProjectionMatrix();

  smoke.clear();
  dust.clear();
  drama = 0;
  simTime = 0;
  leader = undefined;
  lastScores.fill(0);
  table = standings(lastScores);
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

  if (!a.ground) a.combo++;
  const points = stompPoints(a.combo, b === leader && b.score > 0);
  if (a === me) {
    stats.kills++;
    stats.best = Math.max(stats.best, a.combo);
    if (a.combo > 1) sound('combo', Math.min(5, a.combo));
  }
  b.combo = 0;
  if (b === me) {
    stats.falls++;
    guide.reset();
  }

  a.score += points;
  if (a !== me) a.rest = 1.5 + rand();

  b.dead = 1;
  b.changed = visualTime;
  b.reborn = -1;
  smoke.spawn(b.p, visualTime + 0.045);
  const range = b.p.distanceTo(me.p);
  if (a === me || b === me || range < 22)
    sound('poof', 0, a === me || b === me ? 1 : 0.45 * (1 - range / 22));

  if (b === me) {
    keys.delete('KeyF');
    keys.delete('flap');
  }
  drop(b.p, b.power < 0 ? b.type : b.power, a, b);
  equip(b, -1);
  b.meteor = false;
  b.dive = false;
  b.tornado = b.dash = 0;

  if (a === me) {
    if (drama <= 0) {
      reward = 0;
      drama = 0.82;
      sound('hit');
      flash('impact');
    }
    el('points').textContent = '+' + points;
    flash('points');
  }
  if (b === me) sound('lost');
  if (a === me) tip('+' + points + ' · Derribaste a ' + b.name);

  if (b === me) {
    tip('');
    drama = reward = 0;
    focus.copy(b.p);
    focus.y += 1.2;
    flash('eggBanner');
  }
}
function seconds(n: number) {
  return (Math.ceil(n * 10) / 10).toFixed(1) + ' s';
}
function power(a: Rider, dir: T.Vector3) {
  if (a.dead) return;
  if (a.power < 0 || active(a) || a.cd > 0) {
    if (a === me)
      deny(a.power < 0 ? 'Come un huevo' : active(a) ? 'Poder en uso' : 'Poder recargando');
    return;
  }
  if (a.power === 0) {
    a.tornado = ability.tornadoSeconds;
    a.v.y = ability.tornadoVy;
    a.energy = Math.max(a.energy, 100 / drain(a.p.y));
    a.dive = false;
    a.ground = false;
  }
  if (a.power === 1) {
    if (a.ground) {
      if (a === me) deny('↑ Necesitas volar');
      return;
    }
    a.meteor = true;
    a.dive = true;
    a.v.y = ability.meteorVy;
  }
  if (a.power === 2) {
    a.dash = ability.dashSeconds;
    a.dive = false;
    a.v.copy(dir).normalize().multiplyScalar(ability.dashSpeed);
    a.v.y = 3;
  }
  if (a === me) tip('');
  a.cd = cooldown[a.power];
  dust.emit(a.p, colors[a.power], 20, 4, 0.84, 0, 1);
  if (a === me) {
    stats.uses++;
    sound('use', a.power);
  }
}

// Tops use the ground test. Resolve walls and ceilings separately.
function shock(a: Rider) {
  for (const b of players) {
    if (a === b || b.dead || b.safe || a.ignore[b.i] > simTime || blocked(a.p, b.p)) continue;
    const result = resolveShock(a.p.distanceTo(b.p));
    if (result === 'stomp') kill(a, b);
    else if (result === 'push') {
      b.v.addScaledVector(b.p.clone().sub(a.p).normalize(), ability.pushSpeed);
      b.v.y = Math.max(b.v.y, ability.pushLift);
      a.ignore[b.i] = b.ignore[a.i] = simTime + contact.ignoreSeconds;
    }
  }
}
function assistDive(dir: T.Vector3, dive: boolean, dt: number) {
  const a = me,
    { p, v } = a;
  if (a.dead || a.ground || a.safe || active(a) || v.y >= 0) guide.reset();
  else {
    const candidates = players
      .filter(
        b =>
          b !== a &&
          !b.dead &&
          !b.safe &&
          !(a.ignore[b.i] > simTime) &&
          p.y > b.p.y &&
          floor(p) <= b.p.y + 0.1 &&
          !blocked(p, b.p)
      )
      .map(b => ({ id: b.i, p: b.p, v: b.v }));
    const correction = guide.update(
      p,
      v,
      dir,
      dive,
      guidance.valueAsNumber,
      candidates,
      pads,
      terrain,
      dt
    );
    if (correction) dir.applyAxisAngle(new V(0, 1, 0), -correction);
    if (guide.ready && simTime - lastCue > 0.85) {
      sound('navigate');
      lastCue = simTime;
    } else if (guide.ready) lastCue = simTime;
  }
}
function move(a: Rider, dt: number) {
  if (a.dead) {
    return;
  }
  const { v, p } = a,
    dir = new V();
  a.safe = Math.max(0, a.safe - dt);

  const oldCd = a.cd,
    wasOn = active(a),
    oldPower = a.power,
    oldEnergy = a.energy;
  a.cd = Math.max(0, a.cd - dt);
  if (oldCd > 0 && !a.cd && a === me) ready();
  a.tornado = Math.max(0, a.tornado - dt);
  a.dash = Math.max(0, a.dash - dt);
  if (!active(a) && a.pending >= 0) equip(a, a.pending);
  let thrust = 1,
    stroke = false;
  let flap: boolean, dive: boolean, use: boolean;
  if (a === me) {
    dir.copy(travel);

    beatAge += dt;
    const tap = keys.delete('flap');
    const hold = keys.has('Space') || (!suppressFlap && !!(buttons & 1));
    thrust = pad.thrust;
    stroke = (tap && beatAge >= 0.195) || (hold && beatAge >= 0.33);
    flap = thrust > 0.12;
    if (tutorial && (stroke || flap)) completed.add('flap');
    dive = pad.dive || (!shiftGround && (keys.has('ShiftLeft') || keys.has('ShiftRight')));
    use = keys.delete('KeyF');
  } else {
    a.rest = Math.max(0, a.rest - dt);
    a.think -= dt;
    if (a.think <= 0) {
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
      a.think = 0.4 + 0.4 * rand();
      a.aim.copy(players[a.target].p).add(new V(rand() * 5 - 2.5, 0, rand() * 5 - 2.5));
      // Break pursuit occasionally so the player can line up a dive.
      if (rand() < 0.2) {
        a.aim.set(rand() * 110 - 55, 0, rand() * 110 - 55);
        a.think = 1.8 + rand();
      }
    }
    let goal = a.aim,
      collect = false,
      reach = a.power < 0 ? 24 : 9;
    for (const e of eggs) {
      if (e.owner && e.lock) continue;
      const d = p.distanceTo(e.obj.position);
      if (d < reach) {
        reach = d;
        goal = e.obj.position;
        collect = true;
      }
    }

    if (!collect) {
      let best = a.i <= 2 ? 72 : 7;
      for (const o of items) {
        if (o.wait) continue;
        const cost = p.distanceTo(o.p) / (o.gem ? 1.45 : 1);
        if (cost < best) {
          best = cost;
          goal = o.p;
          collect = true;
        }
      }
    }
    dir.subVectors(goal, p);
    const dy = dir.y;
    dir.y = 0;
    const dist = dir.length();

    dir.normalize();
    if (collect && eggs.some(e => e.owner && e.obj.position === goal)) dir.multiplyScalar(0.72);
    flap = dy > (collect ? 2.3 : -4) && a.energy > (a.ground ? 65 : 5) && dist < 35;
    dive = dist < 3 && dy < -2;
    if (dive && !a.dive) a.rest = 1 + rand();
    use =
      !collect &&
      ((a.power === 0 && dy > 0) ||
        (a.power === 1 && dive) ||
        (a.power === 2 && dist > 8 && dist < 20));
    if (a.rest > 0 && !collect && !dive) {
      dir.multiplyScalar(0.22);
      flap = false;
      use = false;
    }
  }
  if (use) power(a, dir.lengthSq() ? dir : new V(-Math.sin(follow.yaw), 0, -Math.cos(follow.yaw)));

  const sprint =
    a === me && a.ground && !!(buttons & 32 || keys.has('ShiftLeft') || keys.has('ShiftRight'));
  const speed =
    a === me
      ? a.ground
        ? sprint
          ? movement.sprint
          : movement.walk
        : movement.air
      : movement.bot;
  const launch = sprint && (flap || stroke) && a.energy > 0 && Math.hypot(v.x, v.z) > 9;

  if (a === me) assistDive(dir, dive, dt);
  if (!a.dash) {
    const steer = a.ground ? 9 : dir.lengthSq() ? 5 : 2.1;
    v.x = T.MathUtils.damp(v.x, dir.x * speed, steer, dt);
    v.z = T.MathUtils.damp(v.z, dir.z * speed, steer, dt);
    a.dive = a.meteor || (!a.ground && dive);
    const cost = drain(p.y);
    if (a.meteor) v.y = ability.meteorVy;
    else if (a.dive) v.y = T.MathUtils.damp(v.y, movement.diveVy, 6, dt);
    else if (stroke && a.energy > 0) {
      v.y = Math.max(v.y, Math.min(movement.flapLimit, Math.max(-1, v.y) + movement.flapImpulse));
      a.energy = Math.max(0, a.energy - movement.flapCost * cost);
      beatAge = 0;
      sound('flap');
      dust.emit(p, 0xcaffff, 9, 3, 0.36);
    } else if (flap && a.energy > 0) {
      if (a === me && beatAge >= 0.31) {
        beatAge = 0;
        sound('flap');
      }
      v.y = T.MathUtils.damp(v.y, 15 * thrust, v.y > 15 ? 2.5 : 4, dt);
      a.energy = Math.max(0, a.energy - dt * movement.holdCost * cost * (0.45 + 0.55 * thrust));
    } else {
      v.y = T.MathUtils.damp(v.y, -8, v.y > 0 ? 1.55 : 2.6, dt);
      if (!a.ground) a.energy = Math.max(0, a.energy - dt * 3 * (cost - 1));
    }
  }

  if (launch && !a.dash) {
    v.y = Math.max(v.y, 12);
    v.x *= 1.15;
    v.z *= 1.15;
  }
  const prev = p.y;
  p.addScaledVector(v, dt);
  const dist = Math.hypot(p.x, p.z);
  walls(p, prev, 3.4, 0.72, v);
  if (dist > edgeLimit) {
    p.x *= edgeLimit / dist;
    p.z *= edgeLimit / dist;
  }

  const h = floor(p, prev);
  a.landing = Math.max(0, a.landing - dt);
  if (!a.ground && p.y <= h && v.y < -5) {
    a.landing = 0.22;
    dust.emit(p, 0xffe5a2, 12, 2.8, 0.55);
    if (a === me && !a.meteor) sound('land');
  }
  a.ground = p.y <= h + (a.ground ? 0.21 : 0) && v.y <= 0;
  if (a.ground) {
    if (a === me && (keys.has('ShiftLeft') || keys.has('ShiftRight'))) shiftGround = true;
    p.y = h;
    v.y = 0;
    a.energy = Math.min(
      100,
      a.energy + dt * (sprint ? movement.sprintRecharge : movement.recharge)
    );
    a.combo = 0;
    if (a.meteor) {
      burst(p, 0xff5312, 6);
      dust.emit(p, 0xff9233, 65, 13, 1.25, 2);
      shock(a);
    }
    a.meteor = false;
    a.dive = false;
    if (!active(a) && a.pending >= 0) equip(a, a.pending);
  }

  if (a.meteor) dust.emit(p, 0xff5314, 5, 3, 1.65, 2, 2);
  else if (a.dash) dust.emit(p, 0xc589ff, 5, 2, 0.82, 0, 1.7);
  else if (a.tornado) {
    const angle = simTime * 27;
    for (const side of [-1, 1])
      dust.emit(
        new V(p.x + side * 1.9 * Math.cos(angle), p.y, p.z + side * 1.9 * Math.sin(angle)),
        0x65ffe6,
        2,
        1,
        0.68,
        0,
        1
      );
  } else if (a.dive || (!a.ground && v.length() > 15 && Math.random() < 0.35))
    dust.emit(p, 0xe3faff, 1, 0.86, 0.43, 1, 1);
  if (a.power === 1 && !a.meteor && Math.random() < 0.55)
    dust.emit(p, Math.random() > 0.45 ? 0xff5611 : 0xffbd16, 2, 1.2, 0.8, 2, 3.53);

  const pace = Math.hypot(v.x, v.z);
  if (a.ground) {
    a.stride += dt * Math.min(25, pace * 3.1);
    if (pace > 9 && Math.random() < 0.23) dust.emit(p, 0xffe6ae, 1, 1.1, 0.43);
  }
  a.tuck = T.MathUtils.damp(a.tuck, a.ground || (p.y - h < 2 && v.y < 0) ? 0 : 1, 12, dt);
  a.celebrate = Math.max(0, a.celebrate - dt);
  if (a === me) stats.height = Math.max(stats.height, p.y);
  const r = a.body.rotation;
  r.order = 'YXZ';
  const delta = dir.lengthSq() ? Math.atan2(dir.x, dir.z) - r.y : 0;
  const turn = Math.atan2(Math.sin(delta), Math.cos(delta));
  r.y += turn * (1 - Math.exp(-10 * dt));
  r.z = T.MathUtils.damp(r.z, a.ground ? 0 : -0.3 * Math.sin(turn), 7, dt);
  r.x = T.MathUtils.damp(
    r.x,
    a.ground ? Math.min(0.21, pace * 0.015) : T.MathUtils.clamp(-v.y * 0.016, -0.24, 0.58),
    8,
    dt
  );

  a.body.scale.y =
    0.78 -
    0.1 * Math.sin((Math.PI * a.landing) / 0.22) +
    0.055 * Math.sin(a.celebrate * 18) +
    (a.ground
      ? 0.015 * Math.sin(3 * simTime) + 0.035 * Math.abs(Math.sin(a.stride)) * Math.min(1, pace / 4)
      : 0);
  a.body.scale.x = 0.78 + 0.06 * Math.sin((Math.PI * a.landing) / 0.22);
  if (a === me) {
    if (wasOn && !active(a)) {
      if (el('tip').textContent === 'Poder en uso') tip('');
      sound('end', oldPower);
      flash('state');
    }
    if (oldEnergy > 0 && a.energy === 0) {
      sound('spent');
      tip('Sin energía · aterriza');
      flash('bar');
    } else if (oldEnergy > 20 && a.energy <= 20) sound('low');
    if (oldEnergy < 100 && a.energy === 100) sound('full');
  }
}

function duel(a: Rider, b: Rider) {
  if (a.dead || b.dead || a.safe || b.safe || a.ignore[b.i] > simTime) return;
  const top = a.p.y > b.p.y ? a : b,
    low = top === a ? b : a;
  const gap = top.p.y - low.p.y;
  if (gap > contact.height) return;
  const dx = a.p.x - b.p.x,
    dz = a.p.z - b.p.z;
  const result = resolveContact({
    gap,
    previousGap: top.previous.y - low.previous.y,
    dx,
    dz,
    previousDx: a.previous.x - b.previous.x,
    previousDz: a.previous.z - b.previous.z,
    vy: top.v.y,
    grounded: top.ground,
    diving: top.dive,
    blocked: blocked(a.p, b.p),
  });
  if (result === 'none') return;
  if (result === 'stomp') {
    kill(top, low);
    if (!top.meteor) {
      top.v.y = contact.rebound;
      top.dive = false;
      top.energy = Math.min(100, top.energy + contact.energyReward);
    }
    return;
  }
  const d = Math.hypot(dx, dz);
  const normal = new V(d ? dx / d : 1, 0, d ? dz / d : 0);
  a.ignore[b.i] = b.ignore[a.i] = simTime + contact.ignoreSeconds;
  for (const rider of [a, b]) {
    const sign = rider === a ? 1 : -1;
    rider.v.addScaledVector(normal, sign * contact.push - rider.v.dot(normal));
    rider.p.addScaledVector(normal, sign * (contact.separation - d) * 0.5);
    walls(rider.p, rider.p.y, 3.4, 0.72, rider.v);
  }
  if (a === me || b === me) {
    sound('bounce', 0, 1.6);
    dust.emit(me.p, 0xffec91, 14, 4, 0.45, 0, 1);
  }
}

const focus = new V();
type EscapeEgg = (typeof eggs)[number];
function hatch(e: EscapeEgg, captured: boolean) {
  const a = e.owner!;
  const p = e.obj.position;
  spawn(a);
  if (!captured) {
    a.p.copy(p);
    a.p.y = Math.max(p.y - 1.1, floor(p, p.y - 1.08));
    a.ground = a.p.y <= floor(a.p) + 0.02;
    walls(a.p, a.p.y, 3.4, 0.72, a.v);
    a.previous.copy(a.p);
    a.reborn = visualTime;
    smoke.spawn(a.p, visualTime, true);
    a.score += rewards.escape;
    a.celebrate = 0.34;
    dust.emit(a.p, 0xfff0af, 36, 6, 0.83, 1, 1);
    burst(a.p, 0xffda50, 3.8);
    if (a === me) {
      stats.escaped++;
      sound('hatch');
      tip('¡Escapaste! · +' + rewards.escape);
    }
  } else if (a === me) {
    sound('lost');
    follow.center(Math.PI + a.body.rotation.y);
    tip('Te atraparon · Vuelves al combate');
  }
}
function steer(e: EscapeEgg, dt: number) {
  const p = e.obj.position,
    hero = e.owner === me;
  const input = new V();
  let near = Infinity;
  for (const b of players) {
    if (b.dead) continue;
    const d = p.distanceTo(b.p);
    if (d >= near) continue;
    near = d;
    if (!hero) input.subVectors(p, b.p).setY(0).normalize();
  }
  if (hero) {
    input.copy(travel);
    if (keys.delete('hop')) e.buffered = 0.145;
    if (near < egg.dangerRadius && !e.urgent && e.age >= egg.protectedSeconds) sound('danger');
  } else if (Math.hypot(p.x, p.z) > edgeLimit - 4) input.set(-p.x, 0, -p.z).normalize();
  e.urgent = near < egg.dangerRadius && e.age >= egg.protectedSeconds;
  e.jump = Math.max(0, e.jump - dt);
  e.buffered = Math.max(0, e.buffered - dt);
  if (e.age >= 0) {
    const prev = e.age;
    e.age += dt;
    if (hero && prev < egg.protectedSeconds && e.age >= egg.protectedSeconds) sound('exposed');
    if (hero && prev < egg.escapeSeconds - 1 && e.age >= egg.escapeSeconds - 1) sound('soon');
    if (e.age < egg.escapeSeconds && e.grounded && !e.jump && (hero ? e.buffered > 0 : near < 32)) {
      if (!hero) input.applyAxisAngle(new V(0, 1, 0), rand() - 0.5);
      input.normalize();
      e.vx = input.x * egg.hopSpeed;
      e.vz = input.z * egg.hopSpeed;
      e.vy = egg.hopVy;
      e.grounded = false;
      e.jump = hero ? egg.hopDelay : 0.54 + rand() * 0.22;
      e.buffered = 0;
      e.bounces = 0;
      if (hero) sound('hop');
      dust.emit(p, 0xffeaa0, 4, 2, 0.39);
    } else if (e.age < egg.escapeSeconds && !e.grounded && e.bounces === 0) {
      e.vx += input.x * dt * 2;
      e.vz += input.z * dt * 2;
    }
  }
  e.lock = e.age < egg.protectedSeconds || e.age >= egg.escapeSeconds ? 1 : 0;
  e.pose?.(
    simTime,
    e.age,
    e.grounded,
    e.vy,
    input.x * Math.cos(follow.yaw) - input.z * Math.sin(follow.yaw),
    e.urgent,
    hero ? follow.yaw : Math.atan2(input.x, input.z)
  );
  if (hero) {
    const dest = p.clone();
    if (e.age >= 0) dest.y = Math.max(p.y - 0.75, floor(p, p.y - 1.06) + 1.14);
    focus.lerp(dest, 1 - Math.exp(-dt * 13));
  }
}
function step(dt: number) {
  simTime += dt;
  warning -= dt;
  dust.tick(dt);
  notice -= dt;
  if (notice < 0) el('tip').textContent = '';

  for (const a of players) a.previous.copy(a.p);
  for (const a of players) move(a, dt);
  for (const a of players) for (const b of players) if (a.i < b.i) duel(a, b);
  for (let i = eggs.length - 1; i >= 0; i--) {
    const e = eggs[i],
      p = e.obj.position;
    e.life -= dt;

    if (e.owner) {
      steer(e, dt);
      if (e.age >= egg.escapeSeconds + egg.hatchSeconds) {
        hatch(e, false);
        dispose(e.obj);
        eggs.splice(i, 1);
        continue;
      }
    }
    p.x += e.vx * dt;
    p.z += e.vz * dt;
    const edge = Math.hypot(p.x, p.z);
    if (edge > edgeLimit) {
      p.x *= edgeLimit / edge;
      p.z *= edgeLimit / edge;
      e.vx *= -0.5;
      e.vz *= -0.5;
    }

    const last = p.y - 1.1;
    const ground = floor(p, last) + 1.1;
    e.vy -= dt * 23;
    p.y += e.vy * dt;

    const eggVel = new V(e.vx, e.vy, e.vz);
    p.y -= 1.1;
    walls(p, last, 2.2, 0.55, eggVel);
    p.y += 1.1;
    e.vx = eggVel.x;
    e.vy = eggVel.y;
    e.vz = eggVel.z;

    if (p.y <= ground + (e.grounded ? 0.06 : 0) && e.vy <= 0) {
      p.y = ground;
      if (e.owner && e.age < 0) {
        e.age = 0;
        e.vx *= 0.22;
        e.vz *= 0.22;
        if (e.owner === me) sound('land');
      }
      if (e.owner && !e.grounded && e.bounces === 0 && e.owner === me) sound('tap');
      e.grounded = true;
      if (e.bounces && e.vy < -1) {
        e.vy = Math.min(2.15, -e.vy * 0.32);
        e.bounces--;
        e.vx *= 0.67;
        e.vz *= 0.67;
        if (me.p.distanceTo(p) < 20) sound('bounce', 0, 1 - me.p.distanceTo(p) / 21);
      } else e.vy = e.vx = e.vz = 0;
    } else {
      e.grounded = false;
      const drag = e.age < 0 ? 0.59 : 1.1;
      e.vx *= Math.exp(-dt * drag);
      e.vz *= Math.exp(-dt * drag);
      if (e.bounces === 2) dust.emit(p, colors[e.type], 1, 0.6, 0.54);
    }
    if (e.lock) continue;

    let nearest = e.owner ? egg.captureRadius : egg.attractRadius,
      a: Rider | undefined;
    for (const b of players) {
      if (b.dead) continue;
      const distance = Math.hypot(b.p.x - p.x, b.p.y + 1.25 - p.y, b.p.z - p.z);
      if (distance < nearest && !blocked(b.p, p)) {
        nearest = distance;
        a = b;
      }
    }
    if (a && nearest > egg.pickupRadius) {
      p.x += (a.p.x - p.x) * dt * 6;
      p.z += (a.p.z - p.z) * dt * 6;
      p.y += (a.p.y + 1.25 - p.y) * dt * 6;
      a = undefined;
    }
    if (a) {
      if (e.owner) {
        if (a === me) stats.caught++;
        hatch(e, true);
      }
      pickup(a, e.type);
      absorbs.push({ obj: e.obj, from: p.clone(), to: a, age: 0 });
      for (const child of e.obj.children) child.visible = false;
      if (e.obj.material instanceof T.Material) {
        e.obj.material.transparent = true;
        e.obj.material.opacity = 0.65;
      }
      dust.emit(p, colors[e.type], 26, 5, 0.49, 0, 0, a.p);
    }
    if (a || (!e.owner && e.life <= 0)) {
      if (!a) dispose(e.obj);
      eggs.splice(i, 1);
    }
  }

  for (const o of items) {
    if (o.wait > 0) {
      o.wait = Math.max(0, o.wait - dt);
      o.model.visible = o.wait === 0;
      continue;
    }
    for (const a of players) {
      if (a.dead || Math.hypot(a.p.x - o.p.x, a.p.y + 1.4 - o.p.y, a.p.z - o.p.z) > 2.55) continue;
      const value = o.gem ? rewards.crystal : rewards.plume;
      a.score += value;
      o.wait = o.gem ? 57 : 36;
      o.model.visible = false;
      dust.emit(o.p, o.gem ? 0x78ffff : 0xffd12f, 16, 4, 0.47, 0, 0, a.p);
      if (a === me) {
        stats.explore += value;
        if (o.gem) stats.crystals++;
        else stats.plumes++;
        sound(o.gem ? 'crystal' : 'feather', stats.plumes % 5);
        tip('+' + value + (o.gem ? ' · Cristal celeste' : ' · Pluma dorada'));
      }
      break;
    }
  }
  for (let i = absorbs.length - 1; i >= 0; i--) {
    const e = absorbs[i];
    e.age += dt;
    const k = Math.min(1, e.age / 0.23);
    e.obj.position.lerpVectors(e.from, e.to.p, k);
    e.obj.position.y += k * 1.05 + Math.sin(k * Math.PI) * 0.28;
    e.obj.scale.setScalar((1 - k) * 0.9);
    if (k >= 1) {
      dispose(e.obj);
      absorbs.splice(i, 1);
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
  updateScores();
}
function updateScores() {
  if (players.every((a, i) => a.score === lastScores[i])) return;
  const scores = players.map(a => a.score);
  lastScores = scores;
  table = standings(scores);
  if (players[table.leader] === me && leader !== me) completed.add('lead');
  leader = players[table.leader];
}
function leaderName() {
  return leader ? 'Corona · ' + leader.name : table.highest ? 'Empate en cabeza' : 'Sin líder';
}
function checkpoint(closed = false) {
  savedAt = elapsed;
  savedPlumes = stats.plumes;
  return recordResult({
    version: 2,
    id: roundId,
    revision: ++revision,
    closed,
    seconds: Math.floor(elapsed),
    discoveries: sessionDiscoveries,
    place: table.places[players.indexOf(me)],
    score: me.score,
    stats: { ...stats },
  }).then(status => {
    if (status === 'failed' && mode === 'play') tip('No se pudo guardar · Reintenta en pausa');
    return status;
  });
}
function trackAdventure() {
  const found = secrets(simTime, sessionDiscoveries | discovered, me.dead ? undefined : me.p);
  if (found) {
    sessionDiscoveries |= found;
    tip(collection(sessionDiscoveries | discovered));
    sound((sessionDiscoveries | discovered) === 127 ? 'win' : 'crystal');
  }
  if (found || savedPlumes !== stats.plumes || elapsed - savedAt >= 30) void checkpoint();
  if (
    tutorial &&
    hintText &&
    el('tip').textContent === hintText &&
    ((hintKey === 'flap' && completed.has('flap')) ||
      (hintKey === 'stomp' && stats.kills) ||
      (hintKey === 'egg' && stats.eggs) ||
      (hintKey === 'power' && stats.uses))
  ) {
    notice = 0;
    el('tip').textContent = '';
    hintText = '';
  }
  if (notice > 0 || me.dead) return;
  if (completed.delete('lead') && leader === me) {
    tip('¡Tienes la corona!');
    return;
  }
  for (const goal of goals)
    if (stats[goal.key] >= goal.total && !completed.has(goal.key)) {
      completed.add(goal.key);
      tip('✓ ' + goal.text);
      sound('crystal');
      return;
    }
  if (tutorial && elapsed > 1) {
    const hint = !completed.has('flap')
      ? ['Aletea para subir', 'Espacio', 'A', 'flap']
      : !stats.kills
        ? ['En el aire, cae sobre un rival', 'Shift', 'B', 'stomp']
        : !stats.eggs
          ? ['Atrapa el huevo para robar su poder', '', '', 'egg']
          : !stats.uses && me.power >= 0
            ? ['Prueba tu poder', 'F', 'X', 'power']
            : undefined;
    if (hint && !completed.has(hint[0])) {
      completed.add(hint[0]);
      hintKey = hint[3];
      hintText = hint[0] + (hint[1] ? ' · ' + hint[pad.active ? 2 : 1] : '');
      tip(hintText);
    }
  }
}
const ctx = (el('radar') as HTMLCanvasElement).getContext('2d')!;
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
          table.places[players.indexOf(a)] +
          '. ' +
          a.name +
          '</div>'
        : ''
    )
    .join('');
}

const marker = new T.Mesh(
  new T.RingGeometry(1.65, 1.88, 40),
  new T.MeshBasicMaterial({
    side: T.DoubleSide,
    depthTest: false,
    transparent: true,
    opacity: 0.94,
  })
);
marker.rotation.x = -Math.PI / 2;
marker.renderOrder = 10;
const projection = new T.Mesh(
  new T.RingGeometry(0.72, 0.82, 28),
  new T.MeshBasicMaterial({
    color: 0xfff8ca,
    side: T.DoubleSide,
    transparent: true,
    opacity: 0.8,
    depthWrite: false,
  })
);
projection.rotation.x = -Math.PI / 2;
const confirmRing = new T.Mesh(new T.RingGeometry(1.2, 1.34, 32), marker.material);
marker.add(confirmRing);
scene.add(marker, projection);

const stage = new T.Scene();
stage.background = new T.Color(0x19345a);
stage.add(sun.clone(), new T.HemisphereLight(0xffffff, 0xffdab9, 2));
const mascot = models.getObjectByName('Alba')!.clone();
const salute = rig(mascot, 'Alba');
stage.add(mascot);
const endCam = new T.PerspectiveCamera(38, 1, 0.1, 40);
const lookout = titleScene(scene, models);
const style = wardrobe(me.body, lookout.hero, mascot);
let gestureEnd = 0;
function gesture() {
  if (me.ground && !me.dead) gestureEnd = simTime + 1.75;
}
function positionCamera(dt: number, p: T.Vector3, escape?: EscapeEgg) {
  const { yaw } = follow;
  const { distance, ahead, eyeY, targetY } = follow.frame(
    dt,
    p.y,
    Math.hypot(me.v.x, me.v.z),
    me.ground ? 0 : me.v.y,
    me.dive,
    !!escape,
    !!escape && escape.age < 0,
    autoCamera.checked,
    !!guide.target
  );
  const sin = Math.sin(yaw),
    cos = Math.cos(yaw);
  cam.position.set(p.x + sin * distance, eyeY, p.z + cos * distance);
  cam.position.y = Math.max(cam.position.y, terrain(cam.position.x, cam.position.z) + 0.55);
  cam.lookAt(p.x - sin * ahead, targetY, p.z - cos * ahead);
  cam.fov = T.MathUtils.damp(cam.fov, 64 + Math.min(8, p.y * 0.2), 3, dt);
  cam.updateProjectionMatrix();
  world.sight(cam.position, p);
  floating.forEach((m, i) => {
    const a = pads[i + 1],
      dx = a.x - p.x,
      dz = a.z - p.z;
    const along = T.MathUtils.clamp(dx * sin + dz * cos, 0, distance);
    const obscured =
      p.y < a.y &&
      cam.position.y > a.y - a.r * 0.93 &&
      Math.hypot(dx - along * sin, dz - along * cos) < a.r + 1.5;
    m.material.opacity = obscured ? 0.14 : T.MathUtils.damp(m.material.opacity, 1, 12, dt);
    m.material.depthWrite = m.material.opacity > 0.98;
  });
  if (drama > 0.52) cam.position.y += Math.sin(drama * 112) * (drama - 0.52) * 0.49;
}
function draw(t: number, dt: number) {
  style.unlock((discovered | sessionDiscoveries) === 127);
  if (mode === 'start') {
    world.update(t);
    lookout.render(renderer, t, el('cover').dataset.page === 'style' ? style.pose : undefined);
    return;
  }
  lookout.hide();
  if (mode === 'end') {
    document.body.classList.remove('eggMode');
    const win = leader === me;
    endCam.aspect = cam.aspect;
    endCam.updateProjectionMatrix();

    const free =
      innerWidth > 800
        ? document.querySelector('article')!.getBoundingClientRect().left
        : innerWidth;
    const distance = Math.max(10, (5.65 * innerHeight) / free / 0.69);
    const offset = ((innerWidth - free) * 0.344 * distance) / innerHeight;
    endCam.position.set(offset, 3.6, distance);
    endCam.lookAt(offset, 2.7, 0);
    mascot.rotation.y = 0.3 + 0.19 * Math.sin(t * 1.9);
    mascot.position.y = win ? 0.53 * Math.abs(Math.sin(t * 5)) : 0.05 * Math.sin(t * 3);
    salute(t, 0, 0, true, 0, 0, win);
    for (const k of [0, 2]) {
      const w = mascot.getObjectByName('Alba' + k)!;
      w.position.y = 1.36 + Math.sin(t * (win ? 16 : 3)) * (win ? 0.4 : 0.09);
    }
    renderer.render(stage, endCam);
    return;
  }

  world.update(t);
  for (const o of items) {
    if (o.wait) continue;
    o.model.position.y = o.p.y + 0.21 * Math.sin(t * 3 + o.p.x);
    o.model.rotation.y = t * 1.85 + o.p.z;
  }
  const aim = guide.target;
  const target = aim ? players[aim.id] : undefined;
  marker.visible = !!target && !target.dead && !me.dead && !me.ground;
  if (marker.visible && target) {
    marker.position.copy(target.p);
    marker.position.y += 0.15;
    marker.material.color.setHex(guide.ready ? 0x00ff84 : 0xffbf00);
    confirmRing.visible = guide.ready;
  }
  projection.visible = !!guide.landing && !me.dead && !me.ground;
  if (projection.visible && guide.landing) {
    const { x, y, z } = guide.landing;
    projection.position.set(x, y + 0.12, z);
  }
  for (const a of players) {
    const { p, body } = a;
    a.danger.visible = a.meteor && !a.dead;
    if (a.danger.visible) a.danger.position.set(p.x, floor(p) + 0.13, p.z);
    a.art(a.power, active(a), t);

    const win = mode === 'end' && leader === me && a === me;
    const pace = Math.hypot(a.v.x, a.v.z);
    a.pose(t + a.i, a.stride, pace, a.ground, a.tuck, Math.sin(a.celebrate * 9.24), win);

    const elapsed = visualTime - a.changed;
    const hatchAge = a.reborn < 0 ? 10 : visualTime - a.reborn;
    body.visible = a.dead
      ? elapsed < swapAt
      : !a.safe || hatchAge < 0.5 || Math.sin(t * 20) > -0.35;
    if (a.dead && body.visible) {
      const f = T.MathUtils.smoothstep(elapsed, 0, 0.078);
      body.scale.set(0.78 + 0.24 * f, 0.78 - 0.7 * f, 0.78 + 0.24 * f);
    } else if (!a.dead && hatchAge < 0.38) {
      const grow = T.MathUtils.smoothstep(hatchAge, 0, 0.19);
      body.scale.setScalar(
        0.78 * (0.12 + 0.88 * grow) + 0.1 * Math.sin((Math.PI * hatchAge) / 0.38)
      );
    }
    const wing =
      hatchAge < 0.38
        ? 0.42 + Math.sin(hatchAge * 11) * 0.5
        : win
          ? Math.sin(t * 19) * 0.75
          : a.dive
            ? -0.93
            : a.ground
              ? -0.56 - 0.024 * pace + 0.06 * Math.sin(t * 4)
              : a === me
                ? beatAge < 0.21
                  ? Math.sin(beatAge * 30) * 0.82
                  : 0.08 * Math.sin(t * 4)
                : Math.sin(t * 16) * 0.58;
    a.wings.forEach(
      (w, i) => (w.rotation.z = (i ? 1 : -1) * (wing + 0.4 * Math.sin(a.celebrate * 10)))
    );
    if (a === me && gestureEnd > simTime) {
      if (!a.ground || a.dead || pace > 1 || active(a)) gestureEnd = 0;
      else style.pose(a.wings, t);
    }
    a.crown.visible = a === leader && a.score > 0 && !a.dead;
    a.crown.position.copy(p);
    a.crown.quaternion.copy(cam.quaternion);
    a.crown.position.y += 5.45 + 0.12 * Math.sin(t * 3);
    a.shadow.visible = !a.dead;
    a.shadow.position.set(p.x, floor(p) + 0.12, p.z);
  }

  smoke.draw(visualTime);
  for (const e of eggs)
    if (e.owner) {
      const reveal = visualTime - e.owner.changed - swapAt;
      e.obj.visible = reveal >= 0;
      if (e.obj.visible && reveal < 0.08) {
        const f = 0.35 + 0.65 * T.MathUtils.smoothstep(reveal, 0, 0.08);
        e.obj.scale.set(f, 1.35 * f, f);
      }
    }
  const escape = me.dead ? eggs.find(e => e.owner === me) : undefined;
  document.body.classList.toggle('eggMode', !!escape);
  const p = escape ? focus : me.p;
  if (escape) {
    me.shadow.visible = escape.obj.visible;
    const point = escape.obj.position;
    me.shadow.position.set(point.x, floor(point, point.y - 1.06) + 0.12, point.z);
  }
  if (escape) {
    const flight = escape.age < 0;
    const left = Math.max(0, egg.escapeSeconds - escape.age);
    el('eggTime').textContent = flight
      ? 'En el aire'
      : escape.age >= egg.escapeSeconds
        ? '¡Renaciendo!'
        : seconds(left) + ' para renacer';
    el('eggFill').style.width = (flight ? 100 : (left * 100) / egg.escapeSeconds) + '%';
    el('eggHint').textContent =
      escape.age >= egg.escapeSeconds
        ? '¡Lo lograste!'
        : (escape.lock ? 'Protección · ' : escape.urgent ? '¡Cuidado! · ' : '') +
          (pad.active ? 'Palanca + pulsa A' : 'WASD + pulsa Espacio');
  }
  if (mode === 'play') positionCamera(dt, p, escape);
  renderer.render(scene, cam);
  el('combo').textContent =
    me.combo > 1 ? 'COMBO ' + me.combo + '   ×' + comboMultiplier(me.combo) : '';
  el('loot').textContent =
    (lobby.current ? 'Sala ' + lobby.current.code + ' · ' : '') + stats.plumes + ' plumas';
  el('energy').style.width = me.energy + '%';

  const id = me.power,
    running = active(me),
    wait = me.cd > 0;
  const state = me.dead
    ? 'Modo huevo'
    : id < 0
      ? 'Come un huevo'
      : running
        ? 'En uso'
        : wait
          ? 'Recarga · ' + seconds(me.cd)
          : id === 1 && me.ground
            ? 'Solo en vuelo'
            : 'Listo';
  el('power').textContent = powers[id] ?? 'Sin poder';
  el('state').textContent = state;
  el('state').style.color = state === 'Listo' ? '#65ffca' : '#ffe18f';
  el('action').textContent = pad.active ? 'X' : 'F';
  el('alt').textContent = Math.round(p.y) + ' m' + (p.y > 25 ? ' · ×' + drain(p.y).toFixed(1) : '');
  el('fuel').textContent = Math.ceil(me.energy) + '%';
  el('energy').style.background = p.y > 25 ? '#ffc358' : '#5af4ce';
  drawBadge(
    el('badge') as HTMLCanvasElement,
    id,
    id < 0 ? 0 : 1 - me.cd / cooldown[id],
    running,
    t
  );
  const full = mode !== 'play' || keys.has('Tab') || !!(buttons & 256);
  const rank = table.places[players.indexOf(me)];
  el('board').classList.toggle('full', full);
  el('board').innerHTML = full
    ? '<small>CLASIFICACIÓN</small>' + ranking(true)
    : '<b>#' + rank + '</b> · ' + me.score + ' pts';
  ctx.clearRect(0, 0, 152, 152);
  ctx.save();
  ctx.translate(76, 76);
  ctx.rotate(follow.yaw);
  function dot(x: number, z: number, r: number, c: string) {
    ctx.beginPath();
    ctx.arc(x * 0.65, z * 0.65, r, 0, tau);
    ctx.fillStyle = c;
    ctx.fill();
  }
  for (const a of pads.slice(1)) dot(a.x, a.z, a.r * 0.65, '#ffffff33');

  dot(0, -70, 5, '#24a5ea');
  for (const o of items)
    if (!o.wait && (!o.gem || o.p.distanceTo(me.p) < 23))
      dot(o.p.x, o.p.z, o.gem ? 2.4 : 1.15, o.gem ? '#5bfcff' : '#ffdb55');
  for (const e of eggs) if (e.obj.visible) dot(e.obj.position.x, e.obj.position.z, 2, '#8df9fa');
  for (const a of players)
    if (!a.dead && a !== me)
      dot(
        a.p.x,
        a.p.z,
        3,
        a === leader ? 'gold' : lobby.current && a.name.startsWith('J') ? '#6bffde' : '#ff7860'
      );
  dot(p.x, p.z, 5, 'white');
  ctx.restore();
}

const tags = roomTags(scene);
const originalNames = players.map(a => a.name);
let lastTick = -1;
let roomEnded = false;
const lobby = rooms(
  () => {
    reset();
    lastTick = -1;
    roomEnded = false;
    follow.reset((lobby.current!.i * Math.PI) / 4);
    start(false);
    applyRoom(0);
    tip('Sala ' + lobby.current!.code + ' · Comparte el código');
  },
  () => {
    roomEnded = true;
    if (mode === 'play') pause();
    el('party').textContent = 'Conexión perdida · Tu aventura terminó';
    el('resume').hidden = true;
  }
);
function roomInput() {
  const shift = keys.has('ShiftLeft') || keys.has('ShiftRight');
  const flap = keys.delete('flap'),
    hop = keys.delete('hop');
  return {
    x: travel.x,
    z: travel.z,
    flap: flap || hop,
    hold: keys.has('Space') || (!suppressFlap && !!(buttons & 1)) || pad.thrust > 0.12,
    run: !!(buttons & 32) || shift,
    dive: pad.dive || (!shiftGround && shift),
    use: keys.delete('KeyF'),
  };
}
function applyRoom(dt: number) {
  const { i: seat, frame } = lobby.current!;
  const fresh = frame.tick !== lastTick;
  const view = (n: number) => players[n === seat ? 0 : n === 0 ? seat : n];
  const original = lastTick < 0;
  if (fresh) {
    const own = frame.actors[seat];
    if (!original) {
      if (own.stats.kills > stats.kills) {
        tip('¡Derribo!');
        sound('combo', own.combo);
      }
      if (own.stats.eggs > stats.eggs) {
        tip('+' + rewards.egg + ' · ' + powers[own.power]);
        sound('crystal');
      }
      if (own.stats.escaped > stats.escaped) {
        sound('hatch');
        tip('¡Escapaste!');
      }
      if (own.stats.plumes > stats.plumes) sound('feather', own.stats.plumes % 5);
      if (own.stats.crystals > stats.crystals) sound('crystal');
      if (own.stats.uses > stats.uses && own.power >= 0) sound('use', own.power);
      if (me.cd > 0 && !own.cd && own.power >= 0) ready();
      if (own.beat > 0 && own.beat > me.rest && !own.dead) {
        sound('flap');
        beatAge = 0;
      }
    }
    me.rest = own.beat;
    Object.assign(stats, own.stats);
    items.forEach((o, i) => {
      o.wait = Number(frame.items[i]);
      o.model.visible = !o.wait;
    });
    frame.nests.forEach((hidden, i) => (eggs[i].obj.visible = !hidden));
    el('party').textContent =
      'Sala ' +
      lobby.current!.code +
      ' · ' +
      frame.actors.filter(b => b.human).length +
      '/4 · La isla sigue activa';
  }
  tags.clear();
  const blend = 1 - Math.exp(-dt * 32);
  for (const b of frame.actors) {
    const a = view(b.i);
    const change = !!a.dead !== b.dead;
    const snap = original || change || Math.hypot(a.p.x - b.p.x, a.p.z - b.p.z) > 8;
    const k = snap ? 1 : blend;
    a.p.x += (b.p.x - a.p.x) * k;
    a.p.y += (b.p.y - a.p.y) * k;
    a.p.z += (b.p.z - a.p.z) * k;
    if (b.human && a !== me) tags.show(b.i, a.p, cam, b.dead);
    a.v.set(b.v.x, b.v.y, b.v.z);
    a.body.rotation.y +=
      Math.atan2(Math.sin(b.yaw - a.body.rotation.y), Math.cos(b.yaw - a.body.rotation.y)) * k;
    a.stride += dt * Math.hypot(b.v.x, b.v.z);
    if (fresh) {
      a.name = b.human
        ? 'J' + (b.i / 2 + 1) + (a === me ? ' · Tú' : '')
        : b.i === 0
          ? 'Alba'
          : originalNames[b.i];
      a.score = b.score;
      a.combo = b.combo;
      a.dive = b.dive;
      a.ground = b.ground;
      a.safe = b.safe;
      a.energy = b.energy;
      a.tornado = b.tornado;
      a.meteor = b.meteor;
      a.dash = b.dash;
      a.power = b.dead ? -1 : b.power;
      a.cd = b.cd;
      if (change) {
        a.dead = Number(b.dead);
        a.changed = visualTime;
        if (b.dead) {
          a.reborn = -1;
          smoke.spawn(a.p, visualTime);
          drop(a.p, b.power, undefined, a);
          if (a === me) {
            focus.copy(a.p);
            sound('lost');
          }
        } else {
          a.reborn = visualTime;
          a.body.scale.setScalar(0.78);
          const idx = eggs.findIndex(e => e.owner === a);
          if (idx >= 0) dispose(eggs.splice(idx, 1)[0].obj);
        }
      }
    }
    if (b.dead) {
      const e = eggs.find(e => e.owner === a)!;
      e.obj.position.copy(a.p);
      e.obj.position.y += 1.2;
      e.age = b.age;
      e.lock = Math.max(0, egg.protectedSeconds - e.age);
      e.vx = b.v.x;
      e.vz = b.v.z;
      e.vy = b.v.y;
      e.grounded = b.ground;
      e.pose?.(simTime, e.age, b.ground, b.v.y, b.v.x, false, a === me ? follow.yaw : b.yaw);
      if (a === me) focus.copy(e.obj.position);
    }
  }
  if (fresh) {
    lastTick = frame.tick;
    updateScores();
  }
  beatAge += dt;
  simTime += dt;
  dust.tick(dt);
  notice -= dt;
  if (notice <= 0) el('tip').textContent = '';
}

const menus = createMenus({
  play: () => start(true),
  async finish(summary) {
    if (closing) return;
    closing = true;
    el('cover').inert = true;
    const status = await checkpoint(true);
    closing = false;
    el('cover').inert = false;
    if (status === 'failed') {
      el('savePrompt').textContent =
        'No se guardó. Vuelve a intentar o regresa a pausa para seguir jugando.';
      el('accept').textContent = 'Reintentar';
      el('accept').focus();
      return;
    }
    lobby.leave();
    roomEnded = false;
    el('resume').hidden = false;
    if (summary) pause(true);
    else menu();
  },
  exit: menu,
});
function menu() {
  lobby.leave();
  reset();
  mode = 'start';
  // Keep the title free of stale effects, pickup markers and round actors.
  marker.visible = projection.visible = false;
  for (const a of players)
    a.body.visible = a.crown.visible = a.shadow.visible = a.danger.visible = false;
  for (const e of eggs) e.obj.visible = false;
  world.sight(lookout.position, lookout.position);
  for (const m of floating) {
    m.material.opacity = 1;
    m.material.depthWrite = true;
  }
  document.body.classList.remove('eggMode');
  menus.display('home');
}
function results() {
  const place = table.places[players.indexOf(me)];
  el('title').textContent = !table.highest
    ? 'AVENTURA COMPLETA'
    : !leader
      ? '¡EMPATE!'
      : leader === me
        ? '¡VICTORIA!'
        : 'GANA ' + leader.name;
  el('info').textContent = '#' + place + ' de 8 · ' + me.score + ' pts · ' + duration(elapsed);
  el('table').innerHTML = ranking(true);
  el('totals').innerHTML = [
    ['Derribos', stats.kills],
    ['Caídas', stats.falls],
    ['Huevos', stats.eggs],
    ['Escapes', stats.escaped],
    ['Capturas', stats.caught],
    ['Mejor combo', stats.best],
    ['Poderes usados', stats.uses],
    ['Altura máxima', Math.round(stats.height) + ' m'],
    ['Plumas', stats.plumes],
    ['Cristales', stats.crystals],
    ['Exploración', stats.explore + ' pts'],
    ['Combate y huevos', me.score - stats.explore + ' pts'],
  ]
    .map(
      ([label, value], i) =>
        '<div style="animation-delay:' +
        i * 28 +
        'ms"><strong>' +
        value +
        '</strong>' +
        label +
        '</div>'
    )
    .join('');
  el('suggest').textContent =
    '+' + me.score + ' XP · +' + stats.plumes + ' plumas · ¿Otra aventura?';
}
function pause(end = false) {
  mode = end ? 'end' : 'pause';
  keys.clear();
  if (end) sound(leader === me ? 'win' : 'lose');
  document.exitPointerLock?.();
  document.body.classList.remove('eggMode');
  if (end) {
    results();
    menus.display('end');
  } else {
    void checkpoint();
    el('pauseScore').textContent = me.score + ' pts · ' + leaderName() + ' · ' + duration(elapsed);
    el('goals').innerHTML =
      collection(sessionDiscoveries | discovered) +
      '<br>' +
      goals
        .map(g => g.text + ' · ' + (stats[g.key] >= g.total ? '✓' : stats[g.key] + '/' + g.total))
        .join('<br>');
    menus.display('pause');
  }
}
function start(mouse: boolean) {
  if (managingProgress() || roomEnded) return;
  if (mode !== 'pause') tutorial = !hasPlayed;
  if (mode === 'end') reset();
  last = performance.now();
  if (mode === 'start') for (const e of eggs) e.obj.visible = true;
  wake();
  mode = 'play';
  suppressFlap = !!(buttons & 1);
  suppressDive = !!(buttons & 2);
  menus.hide();
  if (mouse) renderer.domElement.requestPointerLock?.()?.catch(() => {});
}

window.addEventListener('pointerdown', wake, { once: true });
window.addEventListener('keydown', wake, { once: true });
window.onkeydown = e => {
  if (closing) return;
  if (managingProgress()) return;
  if (mode !== 'play') {
    if (lobby.type(e.key)) {
      e.preventDefault();
      return;
    }
    menus.key(e);
    return;
  }
  if (e.repeat) return;
  if (e.code.startsWith('Shift')) shiftGround = me.ground;
  if (e.code === 'KeyP' || e.code === 'Escape') {
    pause();
    return;
  }
  if (e.code === 'KeyG') gesture();
  if (e.code === 'KeyC') recenter();
  if (e.code === 'Tab') e.preventDefault();
  if (e.code === 'Space') keys.add(me.dead ? 'hop' : 'flap');
  if (e.code !== 'KeyF' || !me.dead) keys.add(e.code);
};
window.onkeyup = e => {
  if (e.code !== 'KeyF') keys.delete(e.code);
  if (!keys.has('ShiftLeft') && !keys.has('ShiftRight')) shiftGround = false;
};
document.addEventListener('visibilitychange', () => {
  if (document.hidden && mode === 'play') pause();
});
window.onblur = () => {
  if (mode === 'play') pause();
};
window.onmousemove = e => {
  if (mode === 'play' && (document.pointerLockElement || e.buttons)) {
    follow.look(-e.movementX * 0.003, e.movementY * 0.002);
  }
};
renderer.domElement.onclick = () => {
  if (mode === 'play') renderer.domElement.requestPointerLock?.()?.catch(() => {});
};
menu();
let last = performance.now(),
  lastEnd = last;
function frame(now: number) {
  let dt = Math.min(0.1, (now - last) / 1000);
  if (mode === 'play') {
    const activeSeconds = Math.max(0, now - last) / 1000;
    visualTime += activeSeconds;
    elapsed += activeSeconds;
  }
  last = now;
  poll();
  const frameDt = dt;
  if (mode === 'play') cameraInput(frameDt);

  mix(
    mode === 'play',
    drama > 0.37 || reward > 0.49,
    me.dead || me.ground ? 0 : Math.max(0, -me.v.y),
    me.dead ? (eggs.some(e => e.owner === me && e.age >= 3) ? 1.55 : 1.4) : 1,
    Math.max(0, 1 - Math.hypot(me.p.x, me.p.z + 72) / 42)
  );
  if (lobby.current) {
    if (mode === 'play')
      assistDive(
        travel,
        pad.dive || (!shiftGround && (keys.has('ShiftLeft') || keys.has('ShiftRight'))),
        frameDt
      );
    lobby.send(now, mode === 'play', roomInput);
    if (mode === 'play') applyRoom(frameDt);
    dt = 0;
  }
  while (mode === 'play' && dt > 0) {
    const part = Math.min(dt, 1 / 90);

    const age = 0.82 - drama;
    drama = Math.max(0, drama - part);

    const grab = 0.76 - reward;
    reward = Math.max(0, reward - part);
    if (grab < 0.055) {
      dt -= part;
      continue;
    }
    if (grab < 0.36) {
      step(part * (grab < 0.21 ? 0.44 : 0.44 + (0.56 * (grab - 0.21)) / 0.15));
      dt -= part;
      continue;
    }
    if (age >= 0.07)
      step(part * (age < 0.3 ? 0.35 : age < 0.45 ? 0.35 + (0.65 * (age - 0.3)) / 0.15 : 1));
    dt -= part;
  }
  if (mode === 'play') trackAdventure();
  if (mode === 'end') finishTime += (now - lastEnd) / 1000;
  lastEnd = now;
  draw(mode === 'start' ? now / 1000 : simTime + finishTime, frameDt);
  requestAnimationFrame(frame);
}
requestAnimationFrame(frame);
