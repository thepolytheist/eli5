<!-- eli5:generated commit=f4c3e79 -->
# tiny-app

A link shortener: you give it a long URL, it gives you back a short code, and visiting
`/<code>` sends you to the original URL.

## Where it fits

This is the whole project, so this file is the map. There are two halves that talk over HTTP:

- The **browser page** in [`web/`](web/) collects a URL and asks the server to shorten it.
- The **server** in [`src/`](src/ELI5.md) hands out codes, remembers them, and redirects
  visitors. It is the only part that keeps data.

A request's journey: the form in `web/` posts to `/api/links` → the server picks an unused
code and saves it → later, someone opens `/<code>` → the server looks it up, counts the visit,
and redirects.

## What's inside

- [`src/`](src/ELI5.md): the server, its routes, and where links are stored.
- `web/`: one static page and a small script. Simple enough to read directly.
- `package.json`: marks this as an ES-module Node project whose entry point is
  `src/server.js`.

## Gotchas

- The server does not serve the files in `web/`. The page calls `/api/links` on its own
  origin, so it must be hosted somewhere that sends those requests on to the server (for
  example, a reverse proxy in front of both).

- Which storage the server uses is chosen at startup by the `STORE` setting. Without it,
  links live in memory and vanish on restart. See [the store](src/store/ELI5.md).
