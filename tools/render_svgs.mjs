// Rasterise the inline SVG stages of index.html into PNGs the engine can see.
//
//   node tools/render_svgs.mjs godot/assets/plates/pcourt_fp.svg ...
//
// The plan views label their rooms with <text>; Godot's SVG importer draws no
// text at all, so every stage is rendered by the same browser the web build
// uses and the SVG is replaced by its picture.
import { chromium } from '@playwright/test';
import fs from 'node:fs';
import path from 'node:path';

const files = process.argv.slice(2);
if (!files.length) {
  console.error('usage: node tools/render_svgs.mjs <file.svg> [...]');
  process.exit(2);
}

const browser = await chromium.launch();
const page = await browser.newPage({ viewport: { width: 900, height: 640 }, deviceScaleFactor: 2 });
for (const file of files) {
  const svg = fs.readFileSync(file, 'utf8');
  await page.setContent(
    `<!doctype html><html><head><style>
       html,body{margin:0;padding:0;background:transparent}
       svg{display:block;width:900px;height:640px}
     </style></head><body>${svg}</body></html>`,
    { waitUntil: 'load' },
  );
  const el = await page.$('svg');
  if (!el) throw new Error('no <svg> in ' + file);
  const box = await el.boundingBox();
  // where each speaking figure stands, as fractions of the picture: the stage
  // lights the same figure index.html lights with `fpFig.speaking`
  const figures = await page.$$eval('[data-speaker]', (els, origin) => els.map((node) => {
    const r = node.getBoundingClientRect();
    return {
      role: node.getAttribute('data-speaker'),
      x: (r.left - origin.x) / origin.width,
      y: (r.top - origin.y) / origin.height,
      w: r.width / origin.width,
      h: r.height / origin.height,
    };
  }), box);
  const png = file.replace(/\.svg$/, '.png');
  await el.screenshot({ path: png, omitBackground: true });
  fs.writeFileSync(png + '.figures.json', JSON.stringify(figures));
  fs.unlinkSync(file);
  console.log('rendered', path.basename(png), figures.length + ' figure(s)');
}
await browser.close();
