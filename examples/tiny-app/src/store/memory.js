export function memoryStore() {
  const links = new Map();
  return {
    get: async (code) => links.get(code)?.url,
    put: async (code, url) => void links.set(code, { url, hits: 0 }),
    hit: async (code) => void (links.get(code).hits += 1)
  };
}
