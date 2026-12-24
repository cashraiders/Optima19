import { getStore } from '@netlify/blobs';
import { createTimingServer } from '../../lib/timing.mjs';

function openBoard() {
  const store = getStore({ name: 'camber-timing-v1', consistency: 'strong' });
  const key = 'ranked-laps';
  return {
    async read() {
      const current = await store.getWithMetadata(key, { type: 'json' });
      return { entries: current?.data ?? [], revision: current?.etag ?? null };
    },
    async commit(revision, entries) {
      const condition = revision ? { onlyIfMatch: revision } : { onlyIfNew: true };
      const result = await store.setJSON(key, entries, condition);
      return result.modified;
    }
  };
}

export default createTimingServer(openBoard);
