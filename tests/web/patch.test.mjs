// The HTML shim that unpacks the gzipped wasm must be inserted once, and only once.
import { describe, it, expect, beforeAll } from 'vitest';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const ROOT = path.resolve(import.meta.dirname, '..', '..');
const MOCK = '<!DOCTYPE html>\n<html>\n\t<head></head>\n\t<body>\n\t\t<canvas id="canvas"></canvas>\n\t\t<script src="index.js"></script>\n\t</body>\n</html>\n';

let file;

beforeAll(() => {
  const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'bluevase-patch-'));
  file = path.join(dir, 'index.html');
  fs.writeFileSync(file, MOCK);
});

function patch() {
  execFileSync('python3', [path.join(ROOT, 'tools', 'pages', 'patch_wasi.py'), file]);
  return fs.readFileSync(file, 'utf8');
}

describe('patch_wasi.py', () => {
  it('adds a shim that decompresses gzip before the engine loads', () => {
    const html = patch();
    expect(html).toContain('DecompressionStream');
    expect(html.indexOf('DecompressionStream')).toBeLessThan(html.indexOf('src="index.js"'));
    expect(html.match(/DecompressionStream/g)).toHaveLength(1);
  });

  it('is idempotent — a second deploy does not stack shims', () => {
    const html = patch();
    expect(html.match(/DecompressionStream/g)).toHaveLength(1);
    expect(html).toContain('window.fetch');
  });
});
