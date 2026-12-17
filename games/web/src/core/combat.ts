import { ability, contact, points } from './balance';

type Approach = {
  gap: number;
  previousGap: number;
  dx: number;
  dz: number;
  previousDx: number;
  previousDz: number;
  vy: number;
  grounded: boolean;
  diving: boolean;
  blocked: boolean;
};

// The upper rider is chosen at the current step. Measure both gaps in that order.
export function resolveContact(a: Approach): 'none' | 'stomp' | 'bounce' {
  if (a.blocked || a.gap > contact.height) return 'none';
  if (
    a.previousGap >= contact.height &&
    a.previousGap > a.gap &&
    a.vy <= contact.maxStompVy &&
    !a.grounded
  ) {
    // Interpolate at the instant the feet cross the helmet, even during a fast dive.
    const t = (a.previousGap - contact.height) / (a.previousGap - a.gap);
    const x = (1 - t) * a.previousDx + t * a.dx;
    const z = (1 - t) * a.previousDz + t * a.dz;
    if (Math.hypot(x, z) <= (a.diving ? contact.diveRadius : contact.radius)) return 'stomp';
  }
  return Math.hypot(a.dx, a.dz) <= contact.bounceRadius ? 'bounce' : 'none';
}

export function comboMultiplier(combo: number) {
  return Math.min(points.maxMultiplier, 1 + points.comboStep * Math.max(0, combo - 1));
}

export function stompPoints(combo: number, defeatedLeader: boolean) {
  return (defeatedLeader ? points.leader : points.stomp) * comboMultiplier(combo);
}

export function resolveShock(distance: number): 'stomp' | 'push' | 'none' {
  if (distance <= ability.shockRadius) return 'stomp';
  return distance < ability.pushRadius ? 'push' : 'none';
}
