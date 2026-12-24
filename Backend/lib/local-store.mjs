import { mkdir, readFile, rename, writeFile } from 'node:fs/promises';
import { dirname } from 'node:path';

export async function openLocalBoard(file) {
  await mkdir(dirname(file), { recursive: true });
  let state;
  try { state = JSON.parse(await readFile(file, 'utf8')); }
  catch (error) {
    if (error.code !== 'ENOENT') throw error;
    state = { entries: [], revision: 0 };
  }
  let write = Promise.resolve();
  return {
    async read() { return state; },
    commit(revision, entries) {
      const operation = write.then(async () => {
        if (state.revision !== revision) return false;
        const next = { entries, revision: revision + 1 };
        await writeFile(file + '.new', JSON.stringify(next));
        await rename(file + '.new', file);
        state = next;
        return true;
      });
      write = operation.catch(() => {});
      return operation;
    }
  };
}
