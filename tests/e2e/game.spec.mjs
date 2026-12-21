// The game in a browser: load it, walk it, and check that what a scene says
// now stays inside 1793 while its historical note is allowed to look back.
import { test, expect } from '@playwright/test';

async function boot(page) {
  await page.goto('/?dev=1');
  await page.waitForFunction(() => window.__bluevase && window.__bluevase.scene, null, { timeout: 90_000 });
}

async function state(page) {
  return page.evaluate(() => window.__bluevase);
}

test('boots to the prologue with no console errors', async ({ page }) => {
  const errors = [];
  page.on('console', (m) => m.type() === 'error' && errors.push(m.text()));
  page.on('pageerror', (e) => errors.push(String(e)));
  const bad = [];
  page.on('response', (r) => r.status() >= 400 && bad.push(`${r.status()} ${r.url()}`));

  await boot(page);
  const s = await state(page);
  expect(s.scene).toBe('intro');
  expect(s.lang).toBe('en');
  expect(s.choices).toBe(1);
  expect(s.day).toBe(1);
  await expect(page.locator('canvas')).toBeVisible();
  expect(errors).toEqual([]);
  expect(bad).toEqual([]);
});

test('the keyboard drives the story — 1 takes the first reply', async ({ page }) => {
  await boot(page);
  await page.locator('canvas').click({ position: { x: 40, y: 40 } });
  await page.keyboard.press('1');
  await page.waitForFunction(() => window.__bluevase.scene === 'royalCourt');
  expect((await state(page)).title).toContain('St James');
});

test('the prologue can be walked to Canton, and the day advances', async ({ page }) => {
  await boot(page);
  const walk = ['royalCourt', 'countinghouse', 'eic', 'passage', 'canton'];
  // drive it with the number keys, exactly as a player would: the canvas
  // keeps focus across scenes, and no JS-to-engine call can stall the walk
  await page.locator('canvas').click({ position: { x: 40, y: 40 } });
  for (const expected of walk) {
    await page.waitForFunction(() => window.__bluevase.choices > 0, null, { timeout: 30_000 });
    await page.keyboard.press('1');
    await page.waitForFunction((id) => window.__bluevase.scene === id, expected, { timeout: 30_000 });
  }
  const s = await state(page);
  expect(s.scene).toBe('canton');
  expect(s.day).toBeGreaterThan(1);
  expect(s.silver).toBeGreaterThan(0);
  await page.screenshot({ path: 'test-results/canton.png' });
});

test('中文 switches the whole stage, not just the buttons', async ({ page }) => {
  await boot(page);
  await page.evaluate(() => window.bluevase.lang());
  await page.waitForFunction(() => window.__bluevase.lang === 'zh');
  const s = await state(page);
  expect(s.lang).toBe('zh');
  expect(s.title).toBe('序 · 倫敦');
  expect(s.text).toMatch(/[一-龥]/);
  expect(s.choices).toBe(1);
});

test('the ending looks back to 1816; the scene in front of you does not', async ({ page }) => {
  await page.goto('/?dev=1&goto=endB');
  await page.waitForFunction(() => window.__bluevase && window.__bluevase.scene === 'endB', null, { timeout: 90_000 });
  const s = await state(page);
  expect(s.note).toContain('1816');
  expect(s.note).toContain('Amherst');
  expect(s.text).not.toMatch(/\b18\d\d\b/);
  expect(s.text).toContain('Emperor');
  await page.screenshot({ path: 'test-results/ending.png' });
});

test('the hosted page speaks with the reader\'s own voices', async ({ page }) => {
  await page.goto('/?dev=1&goto=viceroy');
  await page.waitForFunction(() => window.__bluevase && window.__bluevase.scene === 'viceroy', null, { timeout: 90_000 });
  expect(await page.evaluate(() => window.__bluevase.voice)).toBe('browser');
  const voices = await page.evaluate(() => window.__bluevaseVoice.voiceCount());
  if (voices === 0) {
    test.skip(true, 'this browser has no speech voices installed');
    return;
  }
  await page.waitForFunction(() => window.__bluevase.spoken > 0, null, { timeout: 60_000 });
});

test('the audience tent speaks in scripted turns and offers the vase', async ({ page }) => {
  await page.goto('/?dev=1&goto=aud3');
  await page.waitForFunction(() => window.__bluevase && window.__bluevase.scene === 'aud3', null, { timeout: 90_000 });
  const s = await state(page);
  expect(s.title).toContain('Presentation');
  expect(s.choices).toBe(3);
});

test('the Emperor speaks, and the plate names the speaker', async ({ page }) => {
  await page.goto('/?dev=1&goto=aud1');
  await page.waitForFunction(() => window.__bluevase && window.__bluevase.scene === 'aud1', null, { timeout: 90_000 });
  // all four turns — Harlow, Poirot, Qianlong, the gloss — must be spoken;
  // a missed end-of-voice event used to leave the Emperor waiting half a minute
  await page.waitForFunction(() => window.__bluevase.say >= 4, null, { timeout: 60_000 });
  const s = await state(page);
  expect(s.say).toBeGreaterThanOrEqual(4);
  expect(s.scene).toBe('aud1');
  await page.screenshot({ path: 'test-results/audience-emperor.png' });
});

test("the court is seen first-person, bird's-eye or as a scroll", async ({ page }) => {
  await page.goto('/?dev=1&goto=royalCourt');
  await page.waitForFunction(() => window.__bluevase && window.__bluevase.scene === 'royalCourt', null, { timeout: 90_000 });
  let s = await state(page);
  expect(s.views).toBe(3);
  expect(s.view).toBe('fp');
  await page.evaluate(() => window.bluevase.view('plan'));
  await page.waitForFunction(() => window.__bluevase.view === 'plan');
  await page.evaluate(() => window.bluevase.view('scroll'));
  await page.waitForFunction(() => window.__bluevase.view === 'scroll');
  s = await state(page);
  expect(s.view).toBe('scroll');
  await page.screenshot({ path: 'test-results/court-scroll.png' });
});

test('the 29-scene build carries its ledger, secrets and side bets', async ({ page }) => {
  await page.goto('/?dev=1&goto=canton');
  await page.waitForFunction(() => window.__bluevase && window.__bluevase.scene === 'canton', null, { timeout: 90_000 });
  let s = await state(page);
  expect(s.secrets_total).toBe(6);
  expect(s.secrets).toBe(0);
  expect(s.score).toBeGreaterThan(0);
  // the tea boy's tip is a side bet: it pays or costs, and leaves you in Canton
  await page.evaluate(() => window.bluevase.choose(3));
  await page.waitForFunction(() => window.__bluevase.scene === 'canton');
  s = await state(page);
  expect(s.scene).toBe('canton');
  await page.screenshot({ path: 'test-results/canton-ledger.png' });
});
