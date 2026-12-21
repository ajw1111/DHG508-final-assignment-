// Cycle 4 — regression tests for what the two readers found.
// See research/feedback.md: a phone layout that had to be readable, and a
// way back that must not pay twice.
import { test, expect } from '@playwright/test';

async function boot(page, query = '/?dev=1') {
  await page.goto(query);
  await page.waitForFunction(() => window.__bluevase && window.__bluevase.scene, null, { timeout: 90_000 });
}

async function state(page) {
  return page.evaluate(() => window.__bluevase);
}

test('a phone gets a readable layout — feedback A', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await boot(page);
  const s = await state(page);
  expect(s.compact).toBe(true);
  expect(s.aside).toBe(false);
  // the frame must fit inside the design page, or the right edge is cut off
  expect(s.design).toBeLessThanOrEqual(560);
  expect(s.minw[0]).toBeLessThanOrEqual(s.design);
  expect(s.minw[1]).toBeLessThanOrEqual(s.design);
  await page.screenshot({ path: 'test-results/phone-layout.png' });

  // the portrait, map, counters and diary are one tap away
  await page.evaluate(() => window.bluevase.aside());
  await page.waitForFunction(() => window.__bluevase.aside === true);
  await page.evaluate(() => window.bluevase.aside());
  await page.waitForFunction(() => window.__bluevase.aside === false);
});

test('a desktop keeps the full three columns', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await boot(page);
  const s = await state(page);
  expect(s.compact).toBe(false);
  expect(s.aside).toBe(true);
});

test("desktop header buttons keep their own height, not the seal's", async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 900 });
  await boot(page);
  const s = await state(page);
  // they used to stretch to the tall seal and looked like empty slabs
  expect(s.head_btn_h).toBeGreaterThan(24);
  expect(s.head_btn_h).toBeLessThan(44);
});

test('back returns to the scene you left, without paying twice — feedback B', async ({ page }) => {
  await boot(page);
  expect((await state(page)).can_back).toBe(false);

  await page.evaluate(() => window.bluevase.choose(1));
  await page.waitForFunction(() => window.__bluevase.scene === 'royalCourt');
  expect((await state(page)).can_back).toBe(true);

  await page.evaluate(() => window.bluevase.back());
  await page.waitForFunction(() => window.__bluevase.scene === 'intro');
  expect((await state(page)).can_back).toBe(false);
});

test('going back does not run a scene’s onEnter a second time', async ({ page }) => {
  await boot(page, '/?dev=1&goto=chengde');
  await page.waitForFunction(() => window.__bluevase.scene === 'chengde');
  const before = await state(page);
  expect(before.favor).toBe(20); // 10 at the start + 10 for arriving in time

  await page.evaluate(() => window.bluevase.choose(1));
  await page.waitForFunction(() => window.__bluevase.scene === 'aud1');
  await page.evaluate(() => window.bluevase.back());
  await page.waitForFunction(() => window.__bluevase.scene === 'chengde');

  const after = await state(page);
  expect(after.favor).toBe(before.favor); // 30 would mean onEnter ran again
  expect(after.can_back).toBe(false);
});

test('the references panel fits a phone, and Escape closes it', async ({ page }) => {
  await page.setViewportSize({ width: 390, height: 844 });
  await boot(page);
  await page.locator('canvas').click({ position: { x: 40, y: 40 } });

  await page.evaluate(() => window.bluevase.refs());
  await page.waitForFunction(() => window.__bluevase.refs_open === true);

  // the modal used to keep a 640-pixel desktop card and lose its close button
  const s = await state(page);
  expect(s.compact).toBe(true);
  expect(s.refs_w).toBeGreaterThan(0);
  expect(s.refs_w).toBeLessThanOrEqual(s.design);
  await page.screenshot({ path: 'test-results/phone-refs.png' });

  await page.keyboard.press('Escape');
  await page.waitForFunction(() => window.__bluevase.refs_open === false);
});
