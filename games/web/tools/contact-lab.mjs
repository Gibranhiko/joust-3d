// EGG-204. A bounded loopback experiment. No accounts or persistent game state.
import { createServer } from 'node:http';
import { once } from 'node:events';
import { setTimeout as wait } from 'node:timers/promises';
import assert from 'node:assert/strict';
import { createServer as vite } from 'vite';

const loader = await vite({
  configFile: false,
  server: { middlewareMode: true, hmr: false, watch: null },
  optimizeDeps: { noDiscovery: true },
});
const { resolveContact } = await loader
  .ssrLoadModule('/src/core/combat.ts')
  .finally(() => loader.close());
const cases = [
  [0, false, false, 'stomp'],
  [1.45, false, false, 'stomp'],
  [1.85, false, false, 'bounce'],
  [1.85, true, false, 'stomp'],
  [0, false, true, 'none'],
];
const peers = new Set();
const server = createServer((req, res) => {
  if (req.url !== '/events' || req.method !== 'GET' || peers.size >= 2) {
    res.writeHead(404).end();
    return;
  }
  res.writeHead(200, { 'Content-Type': 'application/x-ndjson', 'Cache-Control': 'no-store' });
  res.flushHeaders();
  peers.add(res);
  res.on('close', () => peers.delete(res));
});
const events = [];
async function client(hold) {
  const stream = await fetch('http://127.0.0.1:' + server.address().port + '/events', {
    signal: AbortSignal.timeout(5000),
  });
  assert.ok(stream.ok);
  const received = [],
    drawn = [];
  // A local hit stop may delay presentation, never consumption or server ticks.
  let animation = Promise.resolve(),
    buffer = '';
  for await (const chunk of stream.body.pipeThrough(new TextDecoderStream())) {
    const lines = (buffer + chunk).split('\n');
    buffer = lines.pop();
    for (const line of lines) {
      const event = JSON.parse(line);
      received.push(event);
      animation = animation.then(async () => {
        if (event.tick === 1 && hold) await wait(hold);
        drawn.push(event);
      });
    }
  }
  const atEnd = drawn.length;
  await animation;
  assert.deepEqual(received, events);
  assert.deepEqual(drawn, events);
  return atEnd;
}
server.listen(0, '127.0.0.1');
await once(server, 'listening');
try {
  const clients = Promise.all([client(400), client(0)]);
  async function simulate() {
    for (let i = 0; peers.size < 2; i++) {
      if (i === 200) throw Error('Missing loopback peer');
      await wait(10);
    }
    for (const [dx, diving, blocked, expected] of cases) {
      const outcome = resolveContact({
        gap: 2,
        previousGap: 2.55,
        dx,
        previousDx: dx,
        dz: 0,
        previousDz: 0,
        vy: -3,
        grounded: false,
        diving,
        blocked,
      });
      assert.equal(outcome, expected);
      const event = { tick: events.length + 1, outcome };
      events.push(event);
      for (const peer of peers) peer.write(JSON.stringify(event) + '\n');
      await wait(20);
    }
    for (const peer of peers) peer.end();
  }
  const [[paused, live]] = await Promise.all([clients, simulate()]);
  assert.equal(paused, 0);
  assert.equal(live, cases.length);
  console.log(
    'Dos clientes, cinco contactos idénticos. Cuadros presentados al cierre de red',
    paused,
    live
  );
} finally {
  server.close();
  server.closeAllConnections();
}
