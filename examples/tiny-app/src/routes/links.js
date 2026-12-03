import { randomBytes } from 'node:crypto';

const newCode = () => randomBytes(4).toString('base64url').slice(0, 6);

export async function handleLinks(req, res, store) {
  if (req.method === 'POST' && req.url === '/api/links') {
    const body = await new Promise((ok) => {
      let data = '';
      req.on('data', (c) => (data += c)).on('end', () => ok(JSON.parse(data || '{}')));
    });
    let code = newCode();
    while (await store.get(code)) code = newCode();
    await store.put(code, body.url);
    return res.writeHead(201, { 'content-type': 'application/json' }).end(JSON.stringify({ code }));
  }
  const url = await store.get(req.url.slice(1));
  if (!url) return res.writeHead(404).end();
  await store.hit(req.url.slice(1));
  res.writeHead(302, { location: url }).end();
}
