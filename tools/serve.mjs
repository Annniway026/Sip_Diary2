import { createCustomerProvider } from './customer-provider.mjs';
import { createServer } from 'node:http';
import { readFile } from 'node:fs/promises';
import { pathToFileURL } from 'node:url';

// Explicit allowlist: never serve proposal files, .git, or arbitrary paths.
const files = new Map([
  ['/', ['../index.html', 'text/html']],
  ['/index.html', ['../index.html', 'text/html']],
  ['/src/conversation.js', ['../src/conversation.js', 'text/javascript']],
  ['/src/customer-agent.js', ['../src/customer-agent.js', 'text/javascript']],
  ['/src/pos.js', ['../src/pos.js', 'text/javascript']],
  ['/src/dining.js', ['../src/dining.js', 'text/javascript']],
  ['/src/dining-state.js', ['../src/dining-state.js', 'text/javascript']],
  ['/src/app.js', ['../src/app.js', 'text/javascript']],
  ['/src/navigation.js', ['../src/navigation.js', 'text/javascript']],
  ['/src/map.js', ['../src/map.js', 'text/javascript']],
  ['/src/core.js', ['../src/core.js', 'text/javascript']],
  ['/src/preparation.js', ['../src/preparation.js', 'text/javascript']],
  ['/src/service.js', ['../src/service.js', 'text/javascript']],
  ['/src/economy.js', ['../src/economy.js', 'text/javascript']],
  ['/src/relationships.js', ['../src/relationships.js', 'text/javascript']],
  ['/src/customer-profiles.js', ['../src/customer-profiles.js', 'text/javascript']],
  ['/src/customer-context.js', ['../src/customer-context.js', 'text/javascript']],
  ...['rowan', 'mina', 'jules', 'nico', 'ava', 'theo', 'iris', 'leo', 'sora', 'milo', 'eden', 'kai', 'noor', 'remy', 'lena', 'oscar', 'yuna', 'felix', 'cleo', 'hugo', 'walkin', 'profile.schema'].map(name =>
    [`/src/data/customers/${name}.json`, [`../src/data/customers/${name}.json`, 'application/json']]),
  ['/src/controllers.js', ['../src/controllers.js', 'text/javascript']],
  ['/src/style.css', ['../src/style.css', 'text/css']],
]);
export function createPreviewServer({customerProvider=createCustomerProvider()}={}) {
  return createServer(async (req, res) => {
  const host=req.headers.host;
  if(!/^127\.0\.0\.1(?::\d+)?$|^localhost(?::\d+)?$/.test(host||'')){res.writeHead(403);res.end();return;}
  if(new URL(req.url,'http://localhost').pathname==='/api/customer-reply') {
    const origin=req.headers.origin;
    if(req.method!=='POST' || origin!==`http://${host}` || req.headers['content-type']!=='application/json') {res.writeHead(403);res.end();return;}
    try {
      let body='';
      for await(const chunk of req){body+=chunk;if(Buffer.byteLength(body)>16384){res.writeHead(413);res.end();return;}}
      const result=await customerProvider(JSON.parse(body));
      res.writeHead(200,{'Content-Type':'application/json','Cache-Control':'no-store'});res.end(JSON.stringify(result));
    }catch{res.writeHead(400);res.end('{}');}
    return;
  }
  if(req.method!=='GET'){res.writeHead(405);res.end();return;}
  const file = files.get(new URL(req.url, 'http://localhost').pathname);
  if (!file) { res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' }); res.end('Not found'); return; }
  try {
    const body = await readFile(new URL(file[0], import.meta.url));
    res.writeHead(200, { 'Content-Type': `${file[1]}; charset=utf-8`, 'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff' });
    res.end(body);
  } catch { res.writeHead(500); res.end('Unable to load prototype'); }
  });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const port = Number(process.env.PORT || 4173);
  const server = createPreviewServer();
  server.on('error', error => {
    console.error(error.code === 'EADDRINUSE'
      ? `Port ${port} is already in use. Stop the previous preview server, then run npm start again.`
      : `Preview could not start: ${error.message}`);
    process.exitCode = 1;
  });
  server.listen(port, '127.0.0.1', () => console.log(`SipDiary 2: http://127.0.0.1:${port}`));
}
