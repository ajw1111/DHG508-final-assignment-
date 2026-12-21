# The Blue Vase · 藍瓶貢使 — Godot 4 port

A Godot 4.3 port of the single-file web game in `../template.html`. The same
27 scenes, the same four counters, the same road north, the same free-answer
box and the same four endings — rebuilt as a native project with a proper
scene tree, and with the story extracted from the page rather than retyped.

`template.html` is the source of truth for this port. (`index.html` is a later,
larger build of the web game with extras — secrets, picture hotspots, a court
ledger — that the template does not have; those are deliberately not here.)

---

## Run it

### 1. The voice server (optional)

The voices come from the small Python server (macOS `say`). Start it once:

```bash
python3 tts_server.py          # http://127.0.0.1:8123
```

Without it the game plays silently — the sound effects are synthesised in
Godot and need nothing.

### 2. The game

```bash
godot --path godot --resolution 1440x900
# or, from the project root:  ./start-godot.command
```

---

## What is in the project

```
godot/
├── project.godot              Godot 4.3 project (autoload: Game)
├── scenes/Main.tscn           one Control; the stage is built in code
├── scripts/
│   ├── game.gd                the rules: counters, choices, the road, the
│   │                          free answer, the endings (knows no widgets)
│   ├── lines.gd               the words the game supplies itself: tone,
│   │                          bridges, what the tent and yamen say back
│   ├── main.gd                the stage: seal, portrait, plate, choices, refs
│   ├── map_view.gd            the route map, drawn from data/map.json
│   ├── plate_view.gd          the plates, stacked and kept on one screen
│   ├── sound.gd               bell, click, coin, gong, surf, market — made
│   │                          with arithmetic, no audio files
│   └── voice.gd               the characters' voices, from the server
├── data/
│   ├── nodes.json             27 scenes: text (EN + 中文), choices, costs,
│   │                          diffs, the tent and yamen scripted exchanges
│   ├── meta.json              gifts, panels, plates, captions, the portrait,
│   │                          voice profiles, references, inline ref terms
│   └── map.json               the three-layer map: coast, canal, roads, cities
├── assets/plates/             the historical plates + the 職貢圖 portrait
├── assets/fonts/              Arial Unicode, so the Chinese type is right
└── tests/
    ├── selftest.gd            walks the whole graph and checks it
    └── voice.gd               asks the server for one line per voice
```

### The stage

| Part | What it holds |
| --- | --- |
| **Header** | the 職貢 seal, the title, 中文 / Sound / References, and the day against the Day-52 deadline |
| **Left** | the tribute portrait, the route map, the four counters (銀兩, 面子, 聖眷, 體力), the presents, and the diary |
| **Centre** | the plate and its caption, the scene title, the scene text (with clickable references), the historical note, the replies, and the free-answer box |

The page keeps the web version's 1100-pixel measure, centred in the window.

---

## The rules, as the template writes them

- **Four counters** — silver (0–20000, bar scaled to 1200), face, favour,
  health (0–100), and the day. A scene is lost when health reaches 0: you are
  buried under the willows.
- **The road north** — sea in 5 days, the Grand Canal in 14, the post road in
  20. The sea road meets one event, the other two meet two, drawn from six:
  the storm, the bandit, the dinner, the fever, the inspection, the wall.
- **Provisions, spares, muskets** — bought at the wharf; they soften the
  storm's wounds and change what the bandits see.
- **The journey's close** — Dagu (choose the centrepiece), Peking (Poirot's
  coaching), the kowtow (three readings), Ch'eng-te (10 favour and 5 face if
  you arrive by Day 52; −15 if you do not).
- **The audience** — aud1, aud2 and aud3 each open with a scripted exchange:
  Harlow speaks, Poirot (or Punqua) translates, the Emperor answers, and the
  aside glosses it.
- **The free answer** — a sentence is read for its tone (humble, flatter,
  proud, trade, threat, both, none) by counting the template's keywords; the
  tone moves favour and face, the reply is the template's own line, and the
  scene that follows is the bridge written for *that* sentence. Outside the
  tent the reply waits behind `Continue`; inside the tent the Emperor and
  Poirot answer aloud.
- **The endings** — `favour × 2 + face + (10 in time / −25 late) + the vase
  (8) + the kowtow (6 full, 3 compromise)`, against 185 / 140 / 95.

---

## Re-extracting the content

```bash
python3 tools/extract_godot_data.py
```

It parses `template.html`: the `NODES` literal, the references, the panel map,
the captions, the plates (base64 images and inline SVG), the route map (SVG
paths → polylines) and the portrait from the built page, and writes
`godot/data/*.json` and `godot/assets/plates/`. It prints the scene and choice
counts and lists any statement it could not compile.

---

## Tests

```bash
godot --headless --path godot --script res://tests/selftest.gd
godot --headless --path godot --script res://tests/voice.gd   # needs the server
```

The self-test opens every scene, walks the graph from the prologue, checks that
every choice leads somewhere, verifies the ending arithmetic and the four
bands, reads nine typed sentences for their tone, plays through the King's
answer and the Viceroy's answer, walks the sea and mule roads to Dagu, checks
the deadline at Ch'eng-te, the gift spending, death and the restart. It prints
`SELFTEST PASSED` when it agrees with the template.

### Deep links

`https://blue-vase.pages.dev/?goto=endB&lang=zh` opens any scene, in either
language.  `?dev=1` adds a small JS bridge (`window.bluevase.choose(n)`,
`.lang()`, `.state()`) that the browser tests drive.

### Browser loops

```bash
node tools/browser_audit.mjs https://blue-vase.pages.dev   # headless, 7 scenes + screenshots
node tools/mcp_audit.mjs                                   # the same through @playwright/mcp
```

Both write their evidence to `docs/audit/` (screenshots + JSON). The MCP run
lists the 25 tools the server offers and reads the console through
`browser_console_messages`.

### Dev flags

```bash
godot --path godot -- --shot                 # save a screenshot, then quit
godot --path godot -- --goto=aud1 --zh       # open a scene, in Chinese
godot --path godot -- --goto=royalCourt "--say=We ask for equal trade" --wait
godot --path godot -- --goto=intro --refs    # open the references
godot --path godot -- --goto=intro --pop=pidgin
```

`--shot` brings the window forward and writes `/tmp/godot_ui.png` after the
scene has settled.

---

## On the web

The game exports to WebAssembly and runs in a browser. Threads are off, so
Cloudflare needs no cross-origin isolation headers.

```bash
godot --headless --path . --export-release "Web" build/web/index.html
```

Two things to know about the hosted build:

- **The wasm is 34 MB**, and Cloudflare refuses any file over 25 MiB. The
  deploy script stores it gzipped (`index.wasm.gz`, ~8 MB) and `_worker.js`
  serves it back at `/index.wasm` with `Content-Encoding: gzip`.
- **The voices** on the hosted page come from the reader's browser
  (`speechSynthesis`), the same engine `template.html` used: each character
  keeps his language, rate and pitch, and the subtitles still wait for the
  voice's start and end. Browsers block audio until the first click, and a
  browser with no installed voices shows the lines on a reading pace.
  `?voice=https://your-server` points the game at a TTS server instead.

The bundled font is subset to the story's characters plus GB2312 and Big5,
which keeps the download reasonable without losing typed 中文
(`python3 tools/subset_font.py` rebuilds it from the full face in
`tools/fonts/ArialUnicode-full.ttf`).

The game is live at **https://blue-vase.pages.dev**.

### Deploying to Cloudflare Pages

```bash
tools/deploy_cloudflare.sh            # builds, gzips the wasm, deploys
tools/deploy_cloudflare.sh my-name    # a different Pages project name
```

The first time, run `npx wrangler login` once. The site lands at
`https://<project>.pages.dev`.

## What the port does not have

- **The CSS 3D tilt** of the plates and the map's 3D toggle. The plates are
  shown flat, capped to a share of the stage so the text stays on screen.
- **The animated SVG overlays** on the plates — pennants, clouds, flames,
  walkers. The paintings themselves are intact.
- **`speechSynthesis`** — voices always come from the Python server.
- The `BONUS_POOLS` storylines in the template are never called by it, so they
  are not ported.

## Why the port looks the way it does

- **One scene, built in code** — the stage is assembled in `_ready()`; a
  hand-written `.tscn` for this many nested panels would be unreadable.
- **The rules live in an autoload** — `game.gd` holds the state machine and no
  widgets, so the self-test can drive it headlessly.
- **The data is JSON, not GDScript** — the story stays editable outside the
  engine, and the extractor keeps the two versions in step.
- **Arial Unicode** — Godot's default font has no CJK glyphs.
