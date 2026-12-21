// A local likeness of Cloudflare Pages: the real worker, with a file-backed
// ASSETS binding.  Used by the Playwright suite.
import http from 'node:http';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import worker from './pages/_worker.js';

const TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.js': 'text/javascript',
  '.pck': 'application/octet-stream',
  '.wasm': 'application/wasm',
  '.png': 'image/png',
  '.gz': 'application/gzip',
};

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(process.argv[2] || path.join(here, '..', 'godot', 'build', 'pages'));
const port = Number(process.argv[3] || 8111);

async function assetFetch(request) {
  let pathname = decodeURIComponent(new URL(request.url).pathname);
  if (pathname.endsWith('/')) pathname += 'index.html';
  const file = path.join(root, pathname);
  if (!file.startsWith(root) || !fs.existsSync(file) || !fs.statSync(file).isFile()) {
    return new Response('missing', { status: 404 });
  }
  const headers = { 'content-type': TYPES[path.extname(file)] || 'application/octet-stream' };
  // a dev server: never let the browser keep yesterday's pck
  headers['cache-control'] = 'no-store';
  return new Response(fs.readFileSync(file), { status: 200, headers });
}

const env = { ASSETS: { fetch: assetFetch } };

http
  .createServer(async (req, res) => {
    try {
      const request = new Request(new URL(req.url, `http://${req.headers.host || 'localhost'}`), {
        method: req.method,
        headers: req.headers,
      });
      const response = await worker.fetch(request, env);
      const headers = {};
      response.headers.forEach((value, key) => (headers[key] = value));
      res.writeHead(response.status, headers);
      res.end(Buffer.from(await response.arrayBuffer()));
    } catch (error) {
      res.writeHead(500);
      res.end(String(error));
    }
  })
  .listen(port, '127.0.0.1', () => console.log(`serving ${root} on http://127.0.0.1:${port}`));
