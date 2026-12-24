import { resolve } from 'node:path';
import { createTimingServer } from './lib/timing.mjs';
import { openLocalBoard } from './lib/local-store.mjs';

const repository = await openLocalBoard(resolve('.timing-data/board.json'));
const server = createTimingServer(() => repository);
const requested = Number(process.env.PORT ?? 8787);
server.once('error', error => {
  if (error.code === 'EADDRINUSE' && !process.env.PORT) {
    server.listen(43871, '127.0.0.1');
  } else {
    throw error;
  }
});
server.once('listening', () => {
  console.log('Timing tower is listening at ws://127.0.0.1:' + server.address().port + '/v1/timing');
});
server.listen(requested, '127.0.0.1');
