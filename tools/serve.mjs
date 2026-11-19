import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';

// Explicit allowlist: never serve proposal files, .git, or arbitrary paths.
const files = new Map([
  ['/', ['../index.html', 'text/html']],
  ['/src/app.js', ['../src/app.js', 'text/javascript']],
  ['/src/core.js', ['../src/core.js', 'text/javascript']],
  ['/src/service.js', ['../src/service.js', 'text/javascript']],
  ['/src/style.css', ['../src/style.css', 'text/css']],
]);
const port = Number(process.env.PORT || 4173);
createServer(async (req, res) => {
  const file = files.get(new URL(req.url, 'http://localhost').pathname);
  if (!file) { res.writeHead(404); res.end('Not found'); return; }
  try {
    const body = await readFile(new URL(file[0], import.meta.url));
    res.writeHead(200, { 'Content-Type': `${file[1]}; charset=utf-8`, 'Cache-Control': 'no-store' });
    res.end(body);
  } catch { res.writeHead(500); res.end('Unable to load prototype'); }
}).listen(port, '127.0.0.1', () => console.log(`P03: http://127.0.0.1:${port}`));
