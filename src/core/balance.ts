// Seconds, island units and units per second. Positive Y points up.
export const roundSeconds = 300;
export const contact = {
  height: 2.55,
  maxStompVy: -3,
  radius: 1.45,
  diveRadius: 1.85,
  bounceRadius: 2.2,
  separation: 2.22,
  push: 11,
  ignoreSeconds: 0.35,
  rebound: 13,
  energyReward: 24,
};
export const movement = {
  walk: 5,
  sprint: 13,
  air: 15,
  bot: 9,
  diveVy: -34,
  flapImpulse: 9.4,
  flapLimit: 18,
  flapCost: 3.45,
  holdCost: 13,
  recharge: 85,
  sprintRecharge: 32,
  thinAirHeight: 15,
};
export const ability = {
  tornadoSeconds: 0.5,
  tornadoVy: 33,
  meteorVy: -49,
  shockRadius: 3,
  pushRadius: 6,
  pushSpeed: 17,
  pushLift: 7,
  dashSeconds: 0.27,
  dashSpeed: 52,
};
// Same order as the power IDs: Tornado, Meteorito, Dash.
export const cooldown = [4, 3, 2.5] as const;
export const egg = {
  launchSpeed: 21,
  launchSpread: 4,
  launchVy: 11.5,
  launchVySpread: 1.5,
  protectedSeconds: 1.5,
  rebornProtection: 2,
  captureRadius: 1.93,
  attractRadius: 3.4,
  pickupRadius: 2.35,
  dangerRadius: 6,
  escapeSeconds: 5,
  hatchSeconds: 0.5,
  hopSpeed: 5.5,
  hopVy: 5.55,
  hopDelay: 0.34,
};
export const points = {
  stomp: 10,
  leader: 20,
  comboStep: 0.5,
  maxMultiplier: 3,
  egg: 5,
  escape: 5,
  plume: 2,
  crystal: 8,
};

export function drain(height: number) {
  const t = Math.max(0, (height - movement.thinAirHeight) / movement.thinAirHeight);
  return 1 + 0.27 * t * t + 0.16 * t * t * t;
}
