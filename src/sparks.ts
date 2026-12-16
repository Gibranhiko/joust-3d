import * as T from 'three';
// One draw call, fixed capacity. kind 0 = glow, 1 = feather, 2 = ember.
export function sparks(scene: T.Scene) {
  const n = 1200,
    geo = new T.BufferGeometry();
  const pos = new T.BufferAttribute(new Float32Array(n * 3), 3),
    tint = new T.BufferAttribute(new Float32Array(n * 3), 3),
    data = new T.BufferAttribute(new Float32Array(n * 4), 4);
  geo.setAttribute('position', pos);
  geo.setAttribute('tint', tint);
  geo.setAttribute('info', data);
  const mat = new T.ShaderMaterial({
    transparent: true,
    depthWrite: false,
    vertexShader: `
 attribute vec3 tint;attribute vec4 info;varying vec4 tone;varying vec2 style;
 void main(){
 vec4 eye=modelViewMatrix*vec4(position,1.);
 gl_Position=projectionMatrix*eye;
 gl_PointSize=clamp(info.x*790./max(1.,-eye.z),1.,110.);
 tone=vec4(tint,info.y);style=info.zw;
 }`,
    fragmentShader: `
 varying vec4 tone;varying vec2 style;
 void main(){
 if(tone.a<=0.)discard;
 vec2 p=gl_PointCoord*2.-1.;
 float s=sin(style.y),c=cos(style.y);
 p=mat2(c,-s,s,c)*p;
 float a=1.-smoothstep(.02,1.,length(p));
 if(style.x>.5 && style.x<1.5){
 p.x+=p.y*p.y*.26;
 a=1.-smoothstep(.75,1.,length(p*vec2(3.,1.)));
 a*=.78+.22*sin(29.*p.y+abs(p.x)*20.);
 }
 if(style.x>1.5)a=1.-smoothstep(.12,1.,length(p*vec2(1.65,1.)));
 gl_FragColor=vec4(mix(tone.rgb,vec3(1.),a*a*.62),a*tone.a);
 #include <colorspace_fragment>
 }`,
  });
  const cloud = new T.Points(geo, mat);
  cloud.frustumCulled = false;
  cloud.renderOrder = 4;
  scene.add(cloud);
  const pool = Array.from({ length: n }, () => ({
    p: new T.Vector3(),
    v: new T.Vector3(),
    life: 0,
    d: 0,
    size: 0,
    kind: 0,
    angle: 0,
    target: null as T.Vector3 | null,
  }));
  let index = 0;
  const color = new T.Color(),
    rand = () => Math.random() - 0.5;
  function emit(
    p: T.Vector3,
    c: number,
    count: number,
    speed: number,
    size: number,
    kind = 0,
    height = 0,
    target: T.Vector3 | null = null
  ) {
    for (let i = 0; i < count; i++) {
      const k = index++ % n,
        a = pool[k];
      a.p.copy(p);
      a.p.y += height;
      a.v.set(rand() * 2, rand() * 2 + 0.45, rand() * 2).multiplyScalar(speed);
      if (target) {
        a.p.addScaledVector(a.v, 0.5);
        a.v.setScalar(0);
      }
      a.target = target;
      a.size = size * (1 + rand());
      a.kind = kind;
      a.life = a.d = (kind === 1 ? 0.83 : 0.39) * (1 + rand() * 0.7);
      a.angle = rand() * 6;
      color.setHex(c);
      tint.setXYZ(k, color.r, color.g, color.b);
    }
  }
  function tick(dt: number) {
    for (let k = 0; k < n; k++) {
      const a = pool[k];
      if (!a.life) continue;
      a.life = Math.max(0, a.life - dt);
      if (a.target) {
        a.p.lerp(a.target, Math.min(1, dt * 10));
        a.p.y += dt * 12;
      } else {
        a.v.y -= dt * (a.kind === 1 ? 10 : 3);
        a.p.addScaledVector(a.v, dt);
      }
      pos.setXYZ(k, a.p.x, a.p.y, a.p.z);
      const f = a.life / a.d;
      data.setXYZW(
        k,
        a.size * (0.36 + f * 0.64),
        Math.min(1, 2 * f),
        a.kind,
        a.angle + (a.kind === 1 ? f * 6 : 0)
      );
    }
    pos.needsUpdate = data.needsUpdate = tint.needsUpdate = true;
    geo.setDrawRange(0, Math.min(index, n));
  }
  return {
    emit,
    tick,
    clear() {
      index = 0;
      for (const a of pool) a.life = 0;
      data.array.fill(0);
      tick(0);
    },
  };
}
