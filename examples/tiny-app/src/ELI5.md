<!-- eli5:generated commit=f4c3e79 -->
# src

The server: it answers the browser page's requests, hands out short codes, and turns visits
to a code into redirects.

## Where it fits

- Called by the page in [`web/`](../web/) (to create links) and by anyone opening a short
  link (to be redirected). It does not serve the page itself; see the
  [project overview](../ELI5.md#gotchas).
- Saves and looks up links through [the store](store/ELI5.md). It never touches a database
  directly.
- Up one level: [project overview](../ELI5.md).

## What's inside

- `server.js`: the front door. Starts the HTTP server, picks a store, and sends link-related
  requests to the links route. Everything else gets a 404.
- `routes/links.js`: the actual behavior. Creates codes on `POST /api/links`, and redirects
  on `GET /<code>`.
- [`store/`](store/ELI5.md): where links are kept, behind one small interface.

## `routes/links.js`

This file holds the project's two rules. When creating a link, it keeps generating random
six-character codes until it finds one that isn't taken. When redirecting, it counts the
visit before sending the visitor on. It only talks to the store through `get`, `put` and
`hit`, so it works the same whichever backend is chosen.

## Gotchas

- Short links and the API share one URL space. `server.js` tells them apart with a pattern
  (exactly six letters, digits, `-` or `_`), so a future page at a six-character path would be
  mistaken for a short link.
