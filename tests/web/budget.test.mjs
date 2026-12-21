// The game data and the deploy folder, weighed against their contracts.
import { describe, it, expect } from 'vitest';
import fs from 'node:fs';
import path from 'node:path';

const ROOT = path.resolve(import.meta.dirname, '..', '..');
const nodes = JSON.parse(fs.readFileSync(path.join(ROOT, 'godot', 'data', 'nodes.json'), 'utf8'));
const LIMIT = 25 * 1024 * 1024;

describe('the story data', () => {
  it('is 29 scenes, every one bilingual', () => {
    expect(Object.keys(nodes)).toHaveLength(29);
    for (const [id, node] of Object.entries(nodes)) {
      if (id === 'restart') continue;
      expect(node.text, id).toBeTruthy();
      expect(node.textZh, id).toBeTruthy();
      expect(node.zh, id).toBeTruthy();
    }
  });

  it('gives every reply an English and a Chinese label', () => {
    for (const [id, node] of Object.entries(nodes)) {
      for (const choice of node.choices ?? []) {
        expect(choice.label, id).toBeTruthy();
        expect(choice.labelZh, id).toBeTruthy();
      }
    }
  });

  it('keeps the free-answer scenes honest — a reply always rejoins', () => {
    for (const id of ['intro', 'royalCourt', 'countinghouse', 'eic', 'passage', 'canton', 'viceroy', 'aud1', 'aud2', 'aud3']) {
      expect(nodes[id].ask, id).toBe(true);
      expect(nodes[id].askNext, id).toBeTruthy();
    }
  });
});

describe('the deploy folder', () => {
  const pages = path.join(ROOT, 'godot', 'build', 'pages');

  it('exists and respects the 25 MiB file limit', () => {
    expect(fs.existsSync(pages)).toBe(true);
    for (const name of fs.readdirSync(pages)) {
      const full = path.join(pages, name);
      if (!fs.statSync(full).isFile()) continue;
      expect(fs.statSync(full).size, name).toBeLessThanOrEqual(LIMIT);
    }
  });

  it('ships the wasm gzipped, never raw', () => {
    expect(fs.existsSync(path.join(pages, 'index.wasm'))).toBe(false);
    const gz = fs.readFileSync(path.join(pages, 'index.wasm.gz'));
    expect([gz[0], gz[1]]).toEqual([0x1f, 0x8b]);
  });
});
