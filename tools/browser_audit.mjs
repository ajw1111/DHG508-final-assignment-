// Cycle 3 — headless Playwright, no MCP: walk the published game scene by
// scene, fail on any console error or failed request, and keep a screenshot
// of each one for the record.
//
//   node tools/browser_audit.mjs [base-url]
import { chromium } from '@playwright/test';
import fs from 'node:fs';
import path from 'node:path';

const BASE = process.argv[2] || 'https://blue-vase.pages.dev';
const OUT = path.resolve('docs', 'audit');
fs.mkdirSync(OUT, { recursive: true });

const SCENES = ['intro', 'royalCourt', 'canton', 'viceroy', 'dagu', 'aud1', 'endB'];

const browser = await chromium.launch({ headless: true });
const report = { base: BASE, started: new Date().toISOString(), scenes: [], errors: [] };

for (const scene of SCENES) {
  const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
  const consoleErrors = [];
  const pageErrors = [];
  const badResponses = [];
  page.on('console', (message) => {
    if (message.type() === 'error') consoleErrors.push(message.text());
  });
  page.on('pageerror', (error) => pageErrors.push(String(error)));
  page.on('response', (response) => {
    if (response.status() >= 400) badResponses.push(`${response.status()} ${response.url()}`);
  });

  const started = Date.now();
  const url = `${BASE}/?dev=1&goto=${scene}`;
  await page.goto(url, { waitUntil: 'domcontentloaded' });
  let arrived = true;
  try {
    await page.waitForFunction(
      (target) => window.__bluevase && window.__bluevase.scene === target,
      scene,
      { timeout: 60_000 },
    );
  } catch {
    arrived = false;
  }
  await page.waitForTimeout(600);
  const state = await page.evaluate(() => window.__bluevase || null);
  const shot = path.join(OUT, `scene-${scene}.png`);
  await page.screenshot({ path: shot });

  const entry = {
    scene,
    url,
    arrived,
    title: state?.title ?? '',
    lang: state?.lang ?? '',
    day: state?.day ?? null,
    voice: state?.voice ?? '',
    consoleErrors,
    pageErrors,
    badResponses,
    screenshot: path.relative(process.cwd(), shot),
    ms: Date.now() - started,
  };
  report.scenes.push(entry);
  if (!arrived) report.errors.push(`${scene}: did not open`);
  if (consoleErrors.length || pageErrors.length || badResponses.length) {
    report.errors.push(`${scene}: ${consoleErrors.length} console, ${pageErrors.length} page, ${badResponses.length} http`);
  }
  console.log(
    `${arrived ? '✓' : '✗'} ${scene.padEnd(11)} ${String(entry.ms).padStart(6)} ms  ` +
      `console=${consoleErrors.length} page=${pageErrors.length} http=${badResponses.length}  ` +
      `${state?.title ?? ''}`,
  );
  await page.close();
}

await browser.close();
report.finished = new Date().toISOString();
fs.writeFileSync(path.join(OUT, 'browser-audit.json'), JSON.stringify(report, null, 2));
console.log(`\n${report.scenes.length} scenes · ${report.errors.length} problem(s) · report docs/audit/browser-audit.json`);
process.exit(report.errors.length ? 1 : 0);
