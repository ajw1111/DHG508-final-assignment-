#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Teach the exported page to unpack a gzipped wasm.

Cloudflare refuses any file over 25 MiB and the Godot wasm is 34 MB, so the
deploy stores it gzipped (index.wasm.gz) and the worker serves those bytes at
/index.wasm.  This shim looks at the first two bytes: if they are the gzip
magic, it decompresses before the engine instantiates the module.
"""
import sys

SHIM = """\t\t<script>
\t\t\t// the wasm is stored gzipped (it is over Cloudflare's 25 MiB limit)
\t\t\t(function () {
\t\t\t\tvar original = window.fetch;
\t\t\t\twindow.fetch = function (input, init) {
\t\t\t\t\tvar url = typeof input === "string" ? input : (input && input.url) || "";
\t\t\t\t\tvar call = original.apply(this, arguments);
\t\t\t\t\tif (!/index\\.wasm(\\.gz)?(\\?|$)/.test(url)) return call;
\t\t\t\t\treturn call.then(function (response) {
\t\t\t\t\t\treturn response.arrayBuffer().then(function (buffer) {
\t\t\t\t\t\t\tvar bytes = new Uint8Array(buffer);
\t\t\t\t\t\t\tvar headers = { "Content-Type": "application/wasm" };
\t\t\t\t\t\t\tif (bytes[0] === 0x1f && bytes[1] === 0x8b) {
\t\t\t\t\t\t\t\tvar unpacked = new Blob([buffer]).stream().pipeThrough(new DecompressionStream("gzip"));
\t\t\t\t\t\t\t\treturn new Response(unpacked, { status: 200, headers: headers });
\t\t\t\t\t\t\t}
\t\t\t\t\t\t\treturn new Response(buffer, { status: response.status, headers: headers });
\t\t\t\t\t\t});
\t\t\t\t\t});
\t\t\t\t};
\t\t\t})();
\t\t</script>
"""

VOICE = '\t\t<script src="voice.js"></script>\n'

path = sys.argv[1]
html = open(path, encoding="utf-8").read()
anchor = '\t\t<script src="index.js"></script>'
if anchor in html:
    html = html.replace(SHIM, "")
    html = html.replace(VOICE, "")
    html = html.replace(anchor, VOICE + SHIM + anchor)
open(path, "w", encoding="utf-8").write(html)
print("patched", path)
