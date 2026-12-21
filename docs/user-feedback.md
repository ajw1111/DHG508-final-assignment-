# User feedback → regression tests

Two external testers played the public build (<https://blue-vase.pages.dev>) on
18 November 2026. Their names are withheld; quotations are condensed and
translated from the original messages. A third, final pass on an iPhone by the
author is recorded at the end because it found one more bug of the same family.

---

## Tester A — phone

**Device:** iPhone, Safari, 390 × 844 CSS pixels.

**What happened.** The page opened, but the story text was too small to read
without pinching, the right-hand column was cut off, and the header controls
(`Sound`, `References`) overlapped the date box. The tester could not find a
way to reach the portrait, the map or the counters.

**Diagnosis.** The stage was designed at 1440 × 900 and scaled to a 390-pixel
screen, so 16-pixel type became about 4 pixels. The 300-pixel side column still
occupied its width, leaving roughly 90 pixels for the story, and five header
controls could not fit on one line.

**Fix.**
1. A compact mode for narrow screens (CSS width < 900, or height > width × 1.2)
   sets a 520-unit design width, so body type lands at about 12–13 CSS pixels.
2. The side column starts collapsed; a `☰` button opens it.
3. The header hides the seal, subtitle, deadline and build tag and uses short
   labels (`EN` / `音` / `註` / `←` / `☰`).
4. Two minimum widths that forced the page wider than the screen were removed:
   the free-answer hint now wraps, and the answer field can shrink to zero.

**Regression test.** `tests/e2e/regressions.spec.mjs` →
“a phone gets a readable layout — feedback A”. At 390 × 844 it asserts
`compact === true`, `aside === false`, a design width ≤ 560, and that the
frame's minimum width does not exceed the design width; it then opens and
closes the side column. A screenshot is saved to `test-results/phone-layout.png`.

---

## Tester B — wanted to go back

**Device:** desktop Chrome.

**What happened.** After choosing an expensive reply, the tester wanted to read
the previous scene again and could not. The only option was to restart from the
prologue.

**Diagnosis.** The game only moved forward: `go()` replaced the scene and kept
no history. A naive “back” would also have re-run a scene's `onEnter`, paying
out bonuses twice — for example the +10 favour for arriving at Ch'eng-te.

**Fix.**
1. `game.gd` keeps a scene history; every `go()` except a back-step records the
   scene it left.
2. `back()` returns to that scene **without** re-running `onEnter`.
3. A `←` button appears in the header when a back-step is possible; the `B` key
   does the same.
4. `window.__bluevase.back()` and `.can_back` expose the behaviour to tests.

**Regression test.** `tests/e2e/regressions.spec.mjs` →
“back returns to the scene you left, without paying twice — feedback B” and
“going back does not run a scene's onEnter a second time”. The second test
starts at Ch'eng-te with favour 20, moves to the audience, goes back, and
asserts favour is still 20 (30 would mean the entry effect ran again).

---

## Final pass — references panel on a phone

**Device:** iPhone, Safari, 390 × 844.

**What happened.** The final audit found that the references panel still had a
fixed 640-pixel card. On a phone the card was wider than the screen and the
close button sat off-screen, so opening the references effectively trapped the
player.

**Fix.** The card and its scroll area now size themselves to the viewport when
the panel opens (`main.gd::_show_refs`). `Esc` also closes the panel and the
footnote popup.

**Regression test.** `tests/e2e/regressions.spec.mjs` →
“the references panel fits a phone, and Escape closes it”. It asserts that the
card width is greater than zero and no wider than the design page, and that
`Esc` sets `refs_open` back to false.

---

## What the tests do not cover

Whether a joke lands, whether the pidgin is legible to a first-time reader, and
whether an ending feels earned. Those need readers in the room, not assertions.
