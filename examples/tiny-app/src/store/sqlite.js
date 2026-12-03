import Database from 'better-sqlite3';

// Translates the store interface into SQL. Codes are the primary key; hit counts are
// updated in place so concurrent redirects never lose a count.
export function sqliteStore(file) {
  const db = new Database(file);
  db.pragma('journal_mode = WAL');
  db.exec('CREATE TABLE IF NOT EXISTS links (code TEXT PRIMARY KEY, url TEXT NOT NULL, hits INTEGER NOT NULL DEFAULT 0)');
  const get = db.prepare('SELECT url FROM links WHERE code = ?').pluck();
  const put = db.prepare('INSERT INTO links (code, url) VALUES (?, ?)');
  const hit = db.prepare('UPDATE links SET hits = hits + 1 WHERE code = ?');
  return {
    get: async (code) => get.get(code),
    put: async (code, url) => void put.run(code, url),
    hit: async (code) => void hit.run(code)
  };
}
