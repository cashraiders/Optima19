import { createServer } from 'node:http';
import { WebSocket, WebSocketServer } from 'ws';
import { cars, circuits } from './catalog.mjs';

const version = 1;
const topPerCircuit = 10;
const uuid = /^[0-9a-f]{8}-(?:[0-9a-f]{4}-){3}[0-9a-f]{12}$/i;

function normalizeRun(run) {
  if (!run || typeof run.id !== 'string' || !uuid.test(run.id)) return null;
  if (!Object.hasOwn(cars, run.carID) || !Object.hasOwn(circuits, run.circuitID)) return null;
  if (!Number.isSafeInteger(run.lapMS) || run.lapMS < 1000 || run.lapMS > 3600000) return null;
  return {
    id: run.id.toLowerCase(), carID: run.carID, circuitID: run.circuitID, lapMS: run.lapMS,
    carName: cars[run.carID], circuitName: circuits[run.circuitID]
  };
}

function snapshot(entries) {
  return JSON.stringify({ v: version, type: 'snapshot', entries });
}

function send(socket, value) {
  if (socket.readyState !== WebSocket.OPEN) return;
  if (socket.bufferedAmount > 512000) {
    socket.close(1013, 'Slow connection');
    return;
  }
  socket.send(typeof value === 'string' ? value : JSON.stringify({ v: version, ...value }));
}

export async function insertRun(repository, run) {
  for (let attempt = 0; attempt < 8; attempt++) {
    const { entries, revision } = await repository.read();
    if (entries.some(entry => entry.id === run.id)) return { entries, changed: false };
    const same = entries.filter(entry => entry.circuitID === run.circuitID);
    same.push(run);
    same.sort((a, b) => a.lapMS - b.lapMS || a.id.localeCompare(b.id));
    const leaders = same.slice(0, topPerCircuit);
    if (!leaders.includes(run)) return { entries, changed: false };
    const next = entries.filter(entry => entry.circuitID !== run.circuitID).concat(leaders);
    if (await repository.commit(revision, next)) return { entries: next, changed: true };
  }
  throw new Error('Timing board busy');
}

export function createTimingServer(getRepository) {
  const server = createServer((request, response) => {
    if (request.method === 'GET' && request.url === '/api/health') {
      response.writeHead(200, { 'Content-Type': 'application/json', 'Cache-Control': 'no-store' });
      response.end(JSON.stringify({ service: 'camber-timing', v: version, socket: '/v1/timing' }));
      return;
    }
    response.writeHead(404);
    response.end();
  });
  const sockets = new WebSocketServer({ noServer: true, maxPayload: 4096, perMessageDeflate: false });

  server.on('upgrade', (request, socket, head) => {
    if (request.url !== '/v1/timing') {
      socket.destroy();
      return;
    }
    let repository;
    try {
      repository = getRepository();
    } catch {
      socket.destroy();
      return;
    }
    sockets.handleUpgrade(request, socket, head, client => {
      let queue = Promise.resolve();
      let tokens = 24;
      let refill = Date.now();

      function schedule(operation) {
        queue = queue.then(async () => {
          if (client.readyState === WebSocket.OPEN) await operation();
        }).catch(() => client.close(1013, 'Reconnect to timing tower'));
      }

      schedule(async () => send(client, snapshot((await repository.read()).entries)));
      client.on('error', () => client.terminate());
      client.on('message', (buffer, binary) => {
        if (binary) { client.close(1003, 'Text frames required'); return; }
        const now = Date.now();
        tokens = Math.min(24, tokens + (now - refill) / 400);
        refill = now;
        if (tokens < 1) { client.close(1013, 'Slow down'); return; }
        tokens--;
        let message;
        try { message = JSON.parse(buffer.toString()); }
        catch { client.close(1007, 'Invalid JSON'); return; }
        if (message?.v !== version) { client.close(1008, 'Unknown protocol'); return; }
        if (message.type === 'refresh') {
          schedule(async () => send(client, snapshot((await repository.read()).entries)));
          return;
        }
        if (message.type !== 'submit') { client.close(1008, 'Unknown action'); return; }
        const run = normalizeRun(message.run);
        if (!run) {
          if (typeof message.run?.id === 'string' && uuid.test(message.run.id)) {
            send(client, { type: 'rejected', id: message.run.id });
          } else {
            client.close(1008, 'Invalid run');
          }
          return;
        }
        schedule(async () => {
          const result = await insertRun(repository, run);
          send(client, { type: 'ack', id: run.id });
          if (result.changed) {
            const update = snapshot(result.entries);
            for (const peer of sockets.clients) send(peer, update);
          }
        });
      });
    });
  });
  return server;
}
