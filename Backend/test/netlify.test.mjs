import { test } from 'node:test';
import assert from 'node:assert/strict';
import { once } from 'node:events';
import { mkdtemp, rm } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { getStore, setEnvironmentContext } from '@netlify/blobs';
import { BlobsServer } from '@netlify/blobs/server';
import { WebSocket } from 'ws';
import server from '../netlify/server/index.mjs';
import { cars, circuits } from '../lib/catalog.mjs';

test('production server commits and reads real Blob SDK data through its websocket', { timeout: 10000 }, async context => {
  const directory = await mkdtemp(join(tmpdir(), 'camber-blobs-'));
  const token = crypto.randomUUID();
  const blobs = new BlobsServer({ directory, token, logger: () => {} });
  const { port } = await blobs.start();
  const endpoint = 'http://127.0.0.1:' + port;
  setEnvironmentContext({ siteID: 'camber-test-site', token, edgeURL: endpoint, uncachedEdgeURL: endpoint });
  const sockets = [];
  context.after(async () => {
    sockets.forEach(socket => socket.terminate());
    await new Promise(resolve => server.close(resolve));
    await blobs.stop();
    await rm(directory, { recursive: true, force: true });
  });
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  const wsURL = 'ws://127.0.0.1:' + server.address().port + '/v1/timing';
  const client = new WebSocket(wsURL);
  sockets.push(client);
  const frames = [];
  let wake;
  client.on('message', data => {
    frames.push(JSON.parse(data.toString()));
    wake?.();
  });
  async function next() {
    if (!frames.length) await new Promise(resolve => { wake = resolve; });
    wake = undefined;
    return frames.shift();
  }
  assert.deepEqual((await next()).entries, []);
  const base = { carID: Object.keys(cars)[0], circuitID: Object.keys(circuits)[0] };
  for (const lapMS of [90100, 83234]) {
    const run = { ...base, id: crypto.randomUUID(), lapMS };
    client.send(JSON.stringify({ v: 1, type: 'submit', run }));
    assert.equal((await next()).id, run.id);
    assert.equal((await next()).type, 'snapshot');
  }
  const store = getStore({ name: 'camber-timing-v1', consistency: 'strong' });
  assert.deepEqual((await store.get('ranked-laps', { type: 'json' })).map(entry => entry.lapMS), [83234, 90100]);
});
