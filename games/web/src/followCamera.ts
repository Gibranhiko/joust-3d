// Angles in radians. This controller never reads opponents or writes to the simulation.
const clamp = (n: number, lo: number, hi: number) => Math.max(lo, Math.min(n, hi));
const damp = (a: number, b: number, rate: number, dt: number) =>
  a + (b - a) * (1 - Math.exp(-rate * dt));
const wrap = (angle: number) => Math.atan2(Math.sin(angle), Math.cos(angle));
const delay = 1.5;
const turnRate = Math.PI / 4;
const neutral = 0.38;

export class FollowCamera {
  yaw = 0;
  pitch = neutral;
  movementYaw = 0;
  private anchor: number | undefined;
  private advancing = 0;
  private manual = 0;
  private eggMix = 0;
  private groundEgg = 0;
  private lift = 0;
  private offset = 0;
  private lead = 0;
  private centering?: {
    yaw: number;
    turn: number;
    pitch: number;
    elapsed: number;
    duration: number;
  };

  reset(yaw: number) {
    this.center(yaw);
    this.manual = this.eggMix = this.groundEgg = this.lead = this.lift = 0;
  }

  center(yaw: number) {
    this.centering = undefined;
    this.yaw = this.movementYaw = yaw;
    this.anchor = undefined;
    this.pitch = neutral;
    this.advancing = this.offset = 0;
    this.manual = delay;
  }

  recenter(target: number) {
    const turn = wrap(target - this.yaw);
    this.pitch = Math.min(1.08, this.pitch + this.offset);
    this.offset = 0;
    this.centering = {
      yaw: this.yaw,
      turn,
      pitch: this.pitch,
      elapsed: 0,
      duration: 0.22 + (0.18 * Math.abs(turn)) / Math.PI,
    };
    this.manual = delay;
  }

  look(turn: number, tilt: number) {
    if (!turn && !tilt) return;
    this.centering = undefined;
    this.yaw += turn;
    this.movementYaw += turn;
    // Hand off the current tilt to the player without snapping back on the first input.
    this.pitch = clamp(this.pitch + this.offset + tilt, -0.06, 1.05);
    this.offset = 0;
    this.manual = delay;
  }

  steer(dt: number, x: number, z: number, moving: boolean, automatic: boolean) {
    this.manual = Math.max(0, this.manual - dt);
    const tween = this.centering;
    if (tween) {
      tween.elapsed += dt;
      const t = Math.min(1, tween.elapsed / tween.duration);
      const ease = t * t * (3 - 2 * t);
      this.yaw = tween.yaw + tween.turn * ease;
      this.pitch = tween.pitch + (neutral - tween.pitch) * ease;
      if (t === 1) this.centering = undefined;
    }
    const length = Math.hypot(x, z);
    const angle = Math.atan2(-x, -z);
    // Keep a stable world heading while holding a direction. Only intentional
    // input changes adopt the new camera basis, not stick noise or auto yaw.
    if (length < 0.12 || this.anchor === undefined || Math.abs(wrap(angle - this.anchor)) > 0.25) {
      this.movementYaw = this.yaw;
      this.anchor = length >= 0.12 ? angle : undefined;
    }
    const forward = length > 0.22 && -z > 0.48 * length;
    this.advancing = automatic && moving && forward ? this.advancing + dt : 0;
    if (this.manual || this.advancing < 0.2) return;
    const delta = wrap(this.movementYaw + angle - this.yaw);
    this.yaw += clamp(damp(0, delta, 3.4, dt), -turnRate * dt, turnRate * dt);
    this.pitch = damp(this.pitch, neutral, 2.4, dt);
  }

  frame(
    dt: number,
    height: number,
    speed: number,
    vy: number,
    diving: boolean,
    egg: boolean,
    launched: boolean,
    automatic: boolean,
    aligned = false
  ) {
    this.eggMix = damp(this.eggMix, egg ? 1 : 0, 7, dt);
    this.groundEgg = damp(this.groundEgg, egg && !launched ? 1 : 0, 6, dt);
    const bird = 1 - this.eggMix;
    const vertical = automatic && !egg ? clamp(-vy * 0.008, -0.085, 0.115) : 0;
    const tilt = this.manual || egg ? 0 : diving ? (automatic && aligned ? 0.33 : 0.27) : vertical;
    this.offset = damp(this.offset, tilt, diving ? 6 : 4, dt);
    this.lead = damp(this.lead, automatic && !egg ? clamp((speed - 5) / 10, 0, 1) : 0, 4, dt);
    // Damp short wing beats and touchdowns. Bound lag on rapid dives and respawns.
    this.lift = height + clamp(damp(this.lift, height, 12, dt) - height, -0.95, 0.8);
    const pitch = Math.min(1.08, this.pitch + this.offset);
    const distance = 10 + this.lead * 0.8 - 2.2 * this.groundEgg;
    const ahead = 1.7 + 3.3 * bird + this.lead;
    const targetY = this.lift + 0.3 + 0.8 * bird;
    const rise =
      bird * (distance + ahead) * Math.tan(pitch) +
      this.eggMix * (2.8 + clamp(pitch, 0.1, 0.78) * 6);
    return { distance, ahead, targetY, eyeY: targetY + rise };
  }
}
