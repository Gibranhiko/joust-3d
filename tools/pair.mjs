import { randomInt, randomBytes } from 'node:crypto';
const offers = new Map(),
  peers = new Map();
const expired = { error: 'El código venció o se canceló. Genera otro.' };
function clear(offer) {
  offers.delete(offer.code);
  for (const side of offer.sides) peers.delete(side.token);
}
export function expirePairs() {
  for (const offer of offers.values()) if (offer.until < Date.now()) clear(offer);
}
function attach(offer) {
  const side = { token: randomBytes(24).toString('hex') };
  offer.sides.push(side);
  peers.set(side.token, offer);
  return { token: side.token, code: offer.code };
}
// The code locates a pending exchange. Only the two token holders can approve it.
export function pair(data) {
  expirePairs();
  if (data.action === 'new') {
    if (offers.size >= 8) return { error: 'Intenta en dos minutos' };
    let code;
    do {
      code = String(randomInt(100000, 1000000));
    } while (offers.has(code));
    const offer = {
      code,
      check: String(randomInt(1000, 10000)),
      until: Date.now() + 120000,
      sides: [],
    };
    offers.set(code, offer);
    return attach(offer);
  }
  if (data.action === 'link') {
    const offer = offers.get(data.code);
    if (!offer || offer.sides.length !== 1) return expired;
    return attach(offer);
  }
  const offer = peers.get(data.token);
  if (!offer) return expired;
  if (data.action === 'cancel') {
    clear(offer);
    return {};
  }
  const side = offer.sides.find(s => s.token === data.token),
    other = offer.sides.find(s => s !== side);
  if (!other) return { waiting: true };
  if (data.action === 'yes' && data.check === offer.check) side.ok = true;
  if (!side.ok || !other.ok) return { check: offer.check, confirmed: !!side.ok };
  if (data.action === 'share' && !side.save && data.save?.format === 'eggbound')
    side.save = data.save;
  if (!side.save) return { upload: true };
  if (!other.save) return { waiting: true };
  if (data.action === 'done') {
    side.done = true;
    if (other.done) clear(offer);
    return {};
  }
  return { save: other.save, creator: offer.sides[0] === side };
}
