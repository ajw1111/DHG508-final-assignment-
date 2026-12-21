# Where the missing data was found

`template.html` (modified 2026-10-27) holds **27 scenes / 57 choices** and no secret, hotspot or ledger tables.
`index.html` (modified 2026-11-25) holds **29 scenes / 69 choices** plus:

· HOTSPOTS
· SECRETS
· LEDGER_THRESHOLDS
· ENDING_BANDS
· STATS
· TONE_WORDS
· LOCAL_LINES
· the two scenes countinghouse, macartneyQuay (+5 choices)
· newer revisions of 6 shared scenes (+7 choices, `simIf`, `companions`)

Git confirms nothing was overwritten: `template.html`'s committed blob is
`4e888e35b1ec`, identical to the working copy, and it has only
ever existed in one commit. The richer build was always `index.html`
(committed as `ad404ed406ba`).

## What was written back

`template.recovered.html` — the original page plus the blocks above, copied
verbatim from `index.html` (JavaScript untouched). `recovered/lost-data.json`,
`lost-scenes.md` and `lost-tables.md` hold the same material on its own.

## One honest caveat

Restoring the data does not restore the wiring: `template.html`'s older choices
never point at `countinghouse` or `macartneyQuay`, and its UI has no code for
hotspots, secrets or the ledger. The fully wired build remains `index.html`
(and the Godot port in `godot/`). The recovered page still loads and plays its
old route; only the restored material waits to be wired in.

(`template.html` also keeps its `{PORTRAIT}` / `{AVATAR}` placeholders, so
the portrait shows as a broken image — that is the template's own behaviour,
not part of the loss.)
