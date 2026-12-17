import * as T from 'three';

// One reusable label per human seat. Keep the crown above it and the landing zone clear.
export function roomTags(scene: T.Scene) {
  const tags = new Map<number, T.Sprite>();
  function make(slot: number) {
    const canvas = document.createElement('canvas');
    canvas.width = 128;
    canvas.height = 64;
    const context = canvas.getContext('2d')!;
    context.fillStyle = '#093556';
    context.strokeStyle = '#6bffde';
    context.lineWidth = 5;
    context.beginPath();
    context.roundRect(4, 4, 120, 56, 26);
    context.fill();
    context.stroke();
    context.font = '900 40px system-ui';
    context.textAlign = 'center';
    context.fillStyle = 'white';
    context.fillText('J' + (slot / 2 + 1), 64, 46);
    const map = new T.CanvasTexture(canvas);
    map.colorSpace = T.SRGBColorSpace;
    const tag = new T.Sprite(new T.SpriteMaterial({ map, depthWrite: false }));
    scene.add(tag);
    tags.set(slot, tag);
    return tag;
  }
  return {
    clear() {
      for (const tag of tags.values()) tag.visible = false;
    },
    show(slot: number, p: T.Vector3, cam: T.Camera, dead: boolean) {
      const tag = tags.get(slot) ?? make(slot);
      tag.visible = true;
      tag.position.copy(p);
      tag.position.y += dead ? 3.2 : 4.55;
      const height = T.MathUtils.clamp(cam.position.distanceTo(p) * 0.032, 0.68, 1.65);
      tag.scale.set(height * 2, height, 1);
    },
  };
}
