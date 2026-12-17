// Trusted local network only. Never serve the working tree or the Vite dev server.
import { createServer } from 'node:http';
import { randomBytes, randomInt } from 'node:crypto';
import { isIPv4 } from 'node:net';
import { createServer as vite } from 'vite';
import { pair, expirePairs } from './pair.mjs';
import { portable } from '../portable.mjs';

const host = process.argv[2] ?? '127.0.0.1';
if (!isIPv4(host) || !/^(127\.|10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)/.test(host))
  throw Error('Usa una IPv4 privada de este equipo');
const loader = await vite({
  configFile: false,
  server: { middlewareMode: true, hmr: false, watch: null },
  optimizeDeps: { noDiscovery: true },
});
const { Room, neutral, roomStep } = await loader
  .ssrLoadModule('/src/core/room.ts')
  .finally(() => loader.close());
const html = Buffer.from(
  (await portable()).replace('<html lang="es">', '<html lang="es" data-rooms>')
);
const rooms = new Map(),
  members = new Map();
function leave(token) {
  const m = members.get(token);
  if (!m) return;
  members.delete(token);
  m.party.game.seat(m.i, false);
  m.party.slots.delete(m.i);
  if (!m.party.slots.size) rooms.delete(m.party.code);
}
function join(code) {
  if (code === null) {
    if (rooms.size >= 12) return { error: 'No hay salas libres' };
    do {
      code = String(randomInt(100000, 1000000));
    } while (rooms.has(code));
    rooms.set(code, { code, game: new Room(), slots: new Set() });
  }
  const party = rooms.get(code);
  if (!party) return { error: 'No encontramos esa sala' };
  if (party.slots.size >= 4) return { error: 'La sala ya tiene cuatro jugadores' };
  const i = [0, 2, 4, 6].find(n => !party.slots.has(n));
  const token = randomBytes(24).toString('hex');
  party.slots.add(i);
  party.game.seat(i, true);
  members.set(token, { party, i, last: performance.now(), seq: 0 });
  return { token, code, i, frame: party.game.snapshot() };
}
function update(path, data) {
  if (path === '/pair') return pair(data);
  if (path === '/join') return join(data.code);
  const m = members.get(data.token);
  if (!m) return { error: 'Se perdió la conexión con la sala' };
  if (path === '/leave') {
    leave(data.token);
    return {};
  }
  if (path !== '/play') throw Error();
  const { x, z, seq } = data;
  if (
    !Number.isFinite(x) ||
    !Number.isFinite(z) ||
    Math.abs(x) > 1.01 ||
    Math.abs(z) > 1.01 ||
    !Number.isSafeInteger(seq)
  )
    throw Error();
  const game = m.party.game;
  if (seq > m.seq) {
    m.seq = seq;
    m.last = performance.now();
    const input = game.inputs[m.i];
    input.x = x;
    input.z = z;
    for (const key of ['hold', 'run', 'dive']) input[key] = data[key] === true;
    for (const key of ['flap', 'use']) input[key] ||= data[key] === true;
  }
  return game.snapshot();
}
let previous = performance.now(),
  carry = 0;
const timer = setInterval(() => {
  const now = performance.now();
  carry += Math.min(0.15, (now - previous) / 1000);
  previous = now;
  for (const [token, m] of members) {
    if (now - m.last > 20000) leave(token);
    else if (now - m.last > 300) m.party.game.inputs[m.i] = neutral();
  }
  while (carry >= roomStep) {
    for (const { game } of rooms.values()) game.step();
    carry -= roomStep;
  }
}, 8);
timer.unref();
setInterval(expirePairs, 5000).unref();
const origin = 'http://' + host + ':4180';
const server = createServer(async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('X-Content-Type-Options', 'nosniff');
  if (req.headers.host !== origin.slice(7)) return res.writeHead(403).end();
  if (req.method === 'GET' && req.url === '/')
    return res.writeHead(200, { 'content-type': 'text/html; charset=utf-8' }).end(html);
  if (
    req.method !== 'POST' ||
    req.headers.origin !== origin ||
    req.headers['content-type'] !== 'application/json'
  )
    return res.writeHead(403).end();
  try {
    let body = '';
    for await (const chunk of req) {
      body += chunk;
      if (body.length > (req.url === '/pair' ? 2_000_000 : 1024)) throw Error();
    }
    const result = update(req.url, JSON.parse(body));
    res.writeHead(200, { 'content-type': 'application/json' }).end(JSON.stringify(result));
  } catch {
    res.writeHead(400).end();
  }
});
server.listen(4180, host, () => console.log('Eggbound · ' + origin));
