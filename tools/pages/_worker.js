// The web export's wasm is 34 MB, and Cloudflare refuses any single file
// over 25 MiB.  So the binary is stored gzipped (about 8 MB) and served back
// at its real name; index.html unpacks it in the browser.
export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === "/index.wasm") {
      const gz = new URL("/index.wasm.gz", url);
      const res = await env.ASSETS.fetch(new Request(gz.toString(), request));
      if (!res.ok) return res;
      const headers = new Headers();
      headers.set("Content-Type", "application/wasm");
      headers.set("Cache-Control", "public, max-age=31536000, immutable");
      return new Response(res.body, { status: 200, headers });
    }
    return env.ASSETS.fetch(request);
  },
};
