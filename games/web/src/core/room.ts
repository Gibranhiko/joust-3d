import { ability, contact, cooldown, drain, egg, movement, points } from './balance';
import { resolveContact, resolveShock, stompPoints } from './combat';
import { blocked, floor, radius, terrain, treasures, walls, pads } from './island';
import { standings } from './adventure';

export const roomStep = 1 / 60;
const dt = roomStep;
export type Controls = {
  x: number;
  z: number;
  flap: boolean;
  hold: boolean;
  dive: boolean;
  run: boolean;
  use: boolean;
};
export function neutral(): Controls {
  return { x: 0, z: 0, flap: false, hold: false, dive: false, run: false, use: false };
}
const vector = (x = 0, y = 0, z = 0) => ({ x, y, z });
const distance = (a: ReturnType<typeof vector>, b: ReturnType<typeof vector>) =>
  Math.hypot(a.x - b.x, a.z - b.z);
function spawn(i: number) {
  const angle = (i * Math.PI) / 4;
  return {
    p: vector(Math.sin(angle) * 22, 0, Math.cos(angle) * 22),
    v: vector(),
    yaw: angle + Math.PI,
    safe: egg.rebornProtection,
    dead: false,
    age: 0,
    ground: true,
    dive: false,
    combo: 0,
    energy: 100,
    power: -1,
    pending: -1,
    cd: 0,
    dash: 0,
    meteor: false,
    tornado: 0,
    beat: 0,
  };
}
function create(i: number, human = false) {
  return {
    i,
    human,
    ...spawn(i),
    score: 0,
    stats: {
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
    },
  };
}
type Actor = ReturnType<typeof create>;
const items: { x: number; y: number; z: number; gem: boolean }[] = [];
treasures((x, z, gem = false, y = terrain(x, z)) => items.push({ x, y, z, gem }));
const nests = [...pads.slice(1), vector(0, 0, 13)];
function active(a: Actor) {
  return a.dash > 0 || a.tornado > 0 || a.meteor;
}
function equip(a: Actor, id: number) {
  if (active(a)) {
    a.pending = id;
    return;
  }
  a.power = id;
  a.cd = 0;
  a.pending = -1;
}
function bot(a: Actor, all: Actor[], tick: number) {
  const input = neutral();
  let near = Infinity,
    target = a;
  for (const b of all) {
    if (a === b || b.safe) continue;
    const d = distance(a.p, b.p) + Math.abs(a.p.y - b.p.y) * 0.35;
    if (d < near) {
      near = d;
      target = b;
    }
  }
  if (target === a) return input;
  const k = (a.dead ? -1 : 1) / Math.max(0.1, distance(target.p, a.p));
  input.x = (target.p.x - a.p.x) * k;
  input.z = (target.p.z - a.p.z) * k;
  const gap = a.p.y - target.p.y;
  input.dive = !target.dead && distance(a.p, target.p) < 4.5 && gap > 2.7;
  const cadence = 32 + ((a.i * 7) % 16);
  input.flap =
    (tick + 13 * a.i) % cadence === 0 && (a.dead || (!target.dead && gap < 3 && a.p.y < 25 + a.i));
  input.use = a.power === 1 ? input.dive : near > 9;
  return input;
}
function advance(a: Actor, input: Controls) {
  const { p, v } = a;
  const decay = (value: number) => Math.max(0, value - dt);
  a.safe = decay(a.safe);
  a.cd = decay(a.cd);
  a.beat = decay(a.beat);
  a.dash = decay(a.dash);
  a.tornado = decay(a.tornado);
  const length = Math.hypot(input.x, input.z);
  const x = input.x / Math.max(length, 1),
    z = input.z / Math.max(length, 1);
  if (a.dead) {
    a.age += dt;
    if (a.ground && input.flap && !a.beat) {
      v.x = x * egg.hopSpeed;
      v.z = z * egg.hopSpeed;
      v.y = egg.hopVy;
      a.beat = egg.hopDelay;
    }
    v.y -= 21 * dt;
  } else {
    if (length > 0.1 && !active(a)) a.yaw = Math.atan2(x, z);
    if (a.pending >= 0 && !active(a)) equip(a, a.pending);
    if (input.use && a.power >= 0 && !a.cd && !active(a) && !(a.power === 1 && a.ground)) {
      a.stats.uses++;
      a.cd = cooldown[a.power];
      if (a.power === 0) a.tornado = ability.tornadoSeconds;
      if (a.power === 1) a.meteor = true;
      if (a.power === 2) a.dash = ability.dashSeconds;
    }
    a.dive = a.meteor || (!a.ground && input.dive && !active(a));
    const speed = a.human
      ? a.ground
        ? input.run
          ? movement.sprint
          : movement.walk
        : movement.air
      : movement.bot;
    const blend = 1 - Math.exp(-dt * (a.ground ? 11 : length ? 5 : 2.1));
    v.x += (speed * x - v.x) * blend;
    v.z += (speed * z - v.z) * blend;
    const cost = drain(p.y);
    if (a.dash) {
      v.x = Math.sin(a.yaw) * ability.dashSpeed;
      v.z = Math.cos(a.yaw) * ability.dashSpeed;
      v.y = 0;
    } else if (a.tornado) v.y = ability.tornadoVy;
    else if (a.meteor) v.y = ability.meteorVy;
    else if (a.dive) v.y += (movement.diveVy - v.y) * (1 - Math.exp(-6 * dt));
    else if (a.energy > 0 && !a.beat && (input.flap || input.hold)) {
      v.y = Math.min(movement.flapLimit, Math.max(0, v.y) + movement.flapImpulse);
      a.beat = input.flap ? 0.195 : 0.33;
      a.energy = Math.max(0, a.energy - movement.flapCost * cost);
    } else {
      v.y += (-8 - v.y) * (1 - Math.exp(-dt * (v.y > 0 ? 1.55 : 2.6)));
      a.energy = Math.max(0, a.energy - 3 * dt * (cost - 1));
    }
  }
  const prev = p.y;
  p.x += v.x * dt;
  p.z += v.z * dt;
  p.y += v.y * dt;
  walls(p, prev, a.dead ? 2.2 : 3.4, a.dead ? 0.55 : 0.72, v);
  const edge = Math.max(1, Math.hypot(p.x, p.z) / (radius - 2));
  p.x /= edge;
  p.z /= edge;
  const h = floor(p, prev);
  a.ground = p.y <= h && v.y <= 0;
  if (a.ground) {
    p.y = h;
    v.y = 0;
    a.combo = 0;
    if (a.dead) v.x = v.z = 0;
    else
      a.energy = Math.min(
        100,
        a.energy + dt * (input.run ? movement.sprintRecharge : movement.recharge)
      );
  }
  if (!a.dead) a.stats.height = Math.max(a.stats.height, p.y);
}
export class Room {
  tick = 0;
  actors = Array.from({ length: 8 }, (_, i) => create(i));
  inputs = this.actors.map(() => neutral());
  waits = items.map(() => 0);
  nestWait = nests.map(() => 0);
  private ignore = this.actors.map(() => this.actors.map(() => 0));
  private leader = -1;
  seat(i: number, human: boolean) {
    this.actors[i] = create(i, human);
    this.inputs[i] = neutral();
    for (const row of this.ignore) row[i] = 0;
    this.ignore[i].fill(0);
  }
  private strike(a: Actor, b: Actor) {
    if (b.dead || b.safe) return;
    a.stats.kills++;
    b.stats.falls++;
    a.stats.best = Math.max(a.stats.best, ++a.combo);
    a.score += stompPoints(a.combo, b.i === this.leader);
    b.dead = true;
    b.age = 0;
    b.ground = false;
    b.combo = 0;
    b.dash = b.tornado = b.cd = b.beat = 0;
    b.meteor = b.dive = false;
    if (b.power < 0) b.power = b.i % 3;
    const angle = Math.hypot(b.p.x, b.p.z) > 78 ? Math.atan2(-b.p.x, -b.p.z) : a.yaw;
    b.v = vector(
      Math.sin(angle) * egg.launchSpeed,
      egg.launchVy,
      Math.cos(angle) * egg.launchSpeed
    );
  }
  private collect(a: Actor, id: number) {
    equip(a, id);
    a.score += points.egg;
    a.stats.eggs++;
  }
  step() {
    this.tick++;
    const all = this.actors,
      old = all.map(a => ({ ...a.p }));
    this.leader = standings(all.map(a => a.score)).leader;
    for (const a of all) {
      const input = a.human ? this.inputs[a.i] : bot(a, all, this.tick);
      advance(a, input);
      input.flap = input.use = false;
    }
    for (const a of all) {
      if (a.dead) continue;
      if (a.meteor && a.ground) {
        a.meteor = false;
        for (const b of all)
          if (b !== a && !b.dead && !b.safe && !blocked(a.p, b.p)) {
            const d = distance(a.p, b.p),
              hit = resolveShock(Math.hypot(d, a.p.y - b.p.y));
            if (hit === 'stomp') this.strike(a, b);
            if (hit === 'push') {
              b.v.y = ability.pushLift;
              b.v.x = ((b.p.x - a.p.x) * ability.pushSpeed) / d;
              b.v.z = ((b.p.z - a.p.z) * ability.pushSpeed) / d;
            }
          }
      }
      for (let j = a.i + 1; j < 8; j++) {
        const b = all[j];
        if (a.dead || b.dead || a.safe || b.safe || this.ignore[a.i][j] > this.tick) continue;
        const top = a.p.y > b.p.y ? a : b,
          low = top === a ? b : a;
        const dx = a.p.x - b.p.x,
          dz = a.p.z - b.p.z;
        if (Math.hypot(dx, dz) > contact.bounceRadius + 1) continue;
        const hit = resolveContact({
          gap: top.p.y - low.p.y,
          previousGap: old[top.i].y - old[low.i].y,
          dx,
          dz,
          previousDx: old[a.i].x - old[j].x,
          previousDz: old[a.i].z - old[j].z,
          vy: top.v.y,
          grounded: top.ground,
          diving: top.dive,
          blocked: blocked(a.p, b.p),
        });
        if (hit === 'none') continue;
        this.ignore[a.i][j] = this.tick + contact.ignoreSeconds / dt;
        if (hit === 'bounce') {
          const angle = Math.atan2(dx, dz);
          for (const c of [a, b]) {
            const push = contact.push * (c === a ? 1 : -1);
            c.v.x = push * Math.sin(angle);
            c.v.z = push * Math.cos(angle);
          }
        } else {
          this.strike(top, low);
          if (!top.meteor) {
            top.v.y = contact.rebound;
            top.energy = Math.min(100, top.energy + contact.energyReward);
          }
        }
      }
    }
    for (const a of all) {
      if (a.dead) {
        if (a.age >= egg.escapeSeconds + egg.hatchSeconds) {
          a.stats.escaped++;
          a.score += points.escape;
          Object.assign(a, spawn(a.i), { p: a.p });
        } else if (a.age >= egg.protectedSeconds && a.age < egg.escapeSeconds) {
          const hunter = all.find(
            b =>
              !b.dead &&
              distance(a.p, b.p) < egg.captureRadius &&
              Math.abs(a.p.y - b.p.y) < 2 &&
              !blocked(a.p, b.p)
          );
          if (hunter) {
            this.collect(hunter, a.power);
            hunter.stats.caught++;
            Object.assign(a, spawn(a.i));
          }
        }
        continue;
      }
      for (let i = 0; i < items.length; i++) {
        const item = items[i];
        if (
          this.waits[i] > this.tick ||
          Math.abs(a.p.y - item.y) > 2.55 ||
          distance(a.p, item) > 2.55
        )
          continue;
        this.waits[i] = this.tick + (item.gem ? 57 : 36) / dt;
        const value = item.gem ? points.crystal : points.plume;
        if (item.gem) a.stats.crystals++;
        else a.stats.plumes++;
        a.score += value;
        a.stats.explore += value;
      }
      for (let i = 0; i < nests.length; i++) {
        const site = nests[i];
        if (
          this.nestWait[i] > this.tick ||
          Math.abs(a.p.y - site.y) > 2 ||
          distance(a.p, site) > egg.pickupRadius
        )
          continue;
        this.collect(a, i === nests.length - 1 ? 2 : i % 3);
        this.nestWait[i] = this.tick + 35 / dt;
      }
    }
  }
  snapshot() {
    return {
      tick: this.tick,
      actors: this.actors,
      items: this.waits.map(t => t > this.tick),
      nests: this.nestWait.map(t => t > this.tick),
    };
  }
}
export type RoomFrame = ReturnType<Room['snapshot']>;
