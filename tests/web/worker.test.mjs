// The Pages worker: the 25 MiB workaround, exercised as code.
import { describe, it, expect } from 'vitest';
import worker from '../../tools/pages/_worker.js';

const GZ = new Uint8Array([0x1f, 0x8b, 0x08, 0x00, 0x00]);

function envWith(handler) {
  return { ASSETS: { fetch: handler } };
}

describe('the Cloudflare worker', () => {
  it('serves /index.wasm from the gzipped asset, as wasm, uncached by the browser wrongly', async () => {
    const seen = [];
    const env = envWith(async (request) => {
      seen.push(String(request.url));
      return new Response(GZ, { status: 200, headers: { 'content-type': 'application/gzip' } });
    });
    const res = await worker.fetch(new Request('https://blue-vase.pages.dev/index.wasm'), env);
    expect(seen[0]).toMatch(/\/index\.wasm\.gz$/);
    expect(res.status).toBe(200);
    expect(res.headers.get('content-type')).toBe('application/wasm');
    expect(res.headers.get('content-encoding')).toBeNull();
    expect(res.headers.get('cache-control')).toContain('immutable');
    const body = new Uint8Array(await res.arrayBuffer());
    expect(Array.from(body.slice(0, 2))).toEqual([0x1f, 0x8b]);
  });

  it('passes every other path straight through', async () => {
    const env = envWith(async (request) => {
      const url = new URL(request.url);
      return new Response('page ' + url.pathname, { status: 200 });
    });
    const res = await worker.fetch(new Request('https://blue-vase.pages.dev/index.pck'), env);
    expect(await res.text()).toBe('page /index.pck');
  });

  it('does not invent a wasm when the gz asset is missing', async () => {
    const env = envWith(async () => new Response('gone', { status: 404 }));
    const res = await worker.fetch(new Request('https://blue-vase.pages.dev/index.wasm'), env);
    expect(res.status).toBe(404);
  });
});
