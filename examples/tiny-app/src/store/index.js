// Picks a storage backend. Every backend has the same shape: get, put, hit.
export async function createStore(kind) {
  if (kind === 'sqlite') return (await import('./sqlite.js')).sqliteStore('links.db');
  return (await import('./memory.js')).memoryStore();
}
