import { test } from 'node:test';
import assert from 'node:assert/strict';
import { once } from 'node:events';
import { mkdtemp, rm } from 'node:fs/promises';
import { join } from 'node:path';
import { tmpdir } from 'node:os';
import { setTimeout as sleep } from 'node:timers/promises';
import { WebSocket } from 'ws';
import { createTimingServer, insertRun } from '../lib/timing.mjs';
import { openLocalBoard } from '../lib/local-store.mjs';
import { cars, circuits } from '../lib/catalog.mjs';

function run(lapMS, circuitID = Object.keys(circuits)[0]) {
  const carID = Object.keys(cars)[0];
  return { id: crypto.randomUUID(), carID, circuitID, carName: cars[carID], circuitName: circuits[circuitID], lapMS };
}

async function setup(context) {
  const folder = await mkdtemp(join(tmpdir(), 'camber-tower-'));
  const file = join(folder, 'board.json');
  const repository = await openLocalBoard(file);
  const server = createTimingServer(() => repository);
  const peers = [];
  context.after(async () => {
    for (const socket of peers) socket.terminate();
    await new Promise(resolve => server.close(resolve));
    await rm(folder, { recursive: true, force: true });
  });
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  const port = server.address().port;
  const connect = async () => {
    const socket = new WebSocket('ws://127.0.0.1:' + port + '/v1/timing');
    peers.push(socket);
    const frames = [];
    socket.on('message', data => frames.push(JSON.parse(data.toString())));
    await once(socket, 'open');
    async function next(predicate) {
      for (let attempt = 0; attempt < 200; attempt++) {
        const index = frames.findIndex(predicate);
        if (index >= 0) return frames.splice(index, 1)[0];
        await sleep(5);
      }
      throw new Error('Missing frame: ' + JSON.stringify(frames));
    }
    const initial = await next(frame => frame.type === 'snapshot');
    return { initial, next, send: value => socket.send(JSON.stringify({ v: 1, ...value })) };
  };
  return { connect, port, repository, file };
}

test('lap submissions reach both websocket clients, are acknowledged and survive a restart', async context => {
  const { connect, port, file } = await setup(context);
  const health = await fetch('http://127.0.0.1:' + port + '/api/health');
  assert.equal(health.status, 200);
  assert.equal((await health.json()).socket, '/v1/timing');
  const [runner, spectator] = await Promise.all([connect(), connect()]);
  assert.deepEqual(runner.initial.entries, []);
  const lap = run(85300);
  runner.send({ type: 'submit', run: { ...lap, carName: 'Ignored supplied label' } });
  assert.equal((await runner.next(frame => frame.type === 'ack')).id, lap.id);
  const board = await spectator.next(frame => frame.type === 'snapshot');
  assert.deepEqual(board.entries, [lap]);
  runner.send({ type: 'submit', run: lap });
  await runner.next(frame => frame.type === 'ack');
  const later = await connect();
  assert.deepEqual(later.initial.entries, [lap]);
  assert.deepEqual((await (await openLocalBoard(file)).read()).entries, [lap]);
  runner.send({ type: 'submit', run: { ...lap, carID: 'unknown' } });
  assert.equal((await runner.next(frame => frame.type === 'rejected')).id, lap.id);
  runner.send({ type: 'submit', run: { ...lap, lapMS: 0 } });
  assert.equal((await runner.next(frame => frame.type === 'rejected')).id, lap.id);
  spectator.send({ type: 'refresh' });
  assert.deepEqual((await spectator.next(frame => frame.type === 'snapshot')).entries, [lap]);
});

test('each circuit has ten ordered places with idempotent and concurrent insertion', async context => {
  const { repository } = await setup(context);
  for (let i = 0; i < 13; i++) await insertRun(repository, run(90000 - i * 1000));
  const other = Object.keys(circuits)[1];
  await Promise.all([62000, 64000, 63000, 65000].map(time => insertRun(repository, run(time, other))));
  const { entries } = await repository.read();
  const first = entries.filter(entry => entry.circuitID !== other);
  assert.equal(first.length, 10);
  assert.equal(first[0].lapMS, 78000);
  assert.equal(first[9].lapMS, 87000);
  assert.deepEqual(entries.filter(entry => entry.circuitID === other).map(entry => entry.lapMS), [62000, 63000, 64000, 65000]);
  assert.equal((await insertRun(repository, first[0])).changed, false);
  assert.equal((await insertRun(repository, run(99999))).changed, false);
});
