<!-- eli5:generated commit=f4c3e79 -->
# store

Where short links are remembered. It offers one tiny interface with two interchangeable
backends: one in memory, one in a SQLite file.

## Where it fits

- `server.js` calls `createStore` once at startup to pick a backend.
- After that, only [the links route](../ELI5.md#routeslinksjs) uses it, asking three
  questions: what URL is behind this code (`get`), save this code (`put`), and count a visit
  (`hit`).
- Up one level: [the server](../ELI5.md).

## What's inside

- `index.js`: the switch. Returns the SQLite store for `sqlite`, the memory store otherwise.
- `memory.js`: a plain in-process map. Good for development; forgets everything on restart.
- `sqlite.js`: the durable backend, described below.

## Bridges

`sqlite.js` connects the app's view of links to a SQL database.

**App side:** three async functions. `get` resolves to the URL, or `undefined` for an unknown
code; `put` and `hit` resolve to nothing. The route never sees SQL or rows, but database
errors are not caught here: they reject the call and reach the route.

**Database side:** one `links` table with `code` as the primary key, the `url`, and a `hits`
counter. The table is created on first start if missing.

**Translation:**

- `get` becomes a single-column `SELECT` that returns just the URL, or nothing.
- `put` is an `INSERT`, so a duplicate code would fail at the database. The route avoids
  this by checking `get` first.
- `hit` is an `UPDATE ... SET hits = hits + 1`, done inside the database rather than read,
  add and write, so a count can't be lost even if another process shares the file.
- The database is opened in write-ahead-log mode, which lets other readers of the file keep
  reading while a link is written.

## Gotchas

- The two backends must keep the same shape. Adding a method to one means adding it to both,
  or the route will break only when the other backend is selected.
