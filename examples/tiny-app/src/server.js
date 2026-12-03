import http from 'node:http';
import { createStore } from './store/index.js';
import { handleLinks } from './routes/links.js';

const store = await createStore(process.env.STORE ?? 'memory');

http
  .createServer((req, res) => {
    if (req.url.startsWith('/api/links') || /^\/[\w-]{6}$/.test(req.url)) return handleLinks(req, res, store);
    res.writeHead(404).end();
  })
  .listen(3000);
