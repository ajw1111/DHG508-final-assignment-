# plan.md — The Blue Vase · 藍瓶貢使

> 這是本專題的 Plan-mode 記錄：目標陳述（/goal）、代理與我的來回問答、拍板的架構、風險，
> 以及「做完」的定義。所有決策都由這份文件追蹤，程式與測試則由它落地。

---

## /goal

> **把 `template.html` 這一個單檔網頁遊戲，變成一個可以在瀏覽器遊玩的 Godot 遊戲，
> 內容與規則與原檔逐項一致（27 場、四項數值、三條北上路線、自由作答、四個結局），
> 並公開部署到 Cloudflare，附上一套同時守住「程式邏輯」與「史料邊界」的自動化測試。**

接受標準（Definition of Done）

| # | 條件 | 驗收方式 |
|---|------|----------|
| 1 | 27 場、57 個選項，中英雙語，與 `template.html` 一致 | `tests/test_extractor.py::test_committed_data_matches_the_template` |
| 2 | 四項數值、Day 52 期限、三條路線、六個路上事件、四個結局 | `godot/tests/selftest.gd`（27 場走訪）＋ `pytest` 邊界測試 |
| 3 | 自由作答：語氣判讀 → 反應 → 接回原場 | `selftest.gd::_test_answer_flow`、`_test_yamen_flow` |
| 4 | 瀏覽器可玩，鍵盤 1–9、語言切換、地圖、參考資料 | `tests/e2e/game.spec.mjs`（Playwright 6 項） |
| 5 | 部署到 Cloudflare，單檔不超過 25 MiB | `tests/test_pages_contract.py`、`tests/web/budget.test.mjs` |
| 6 | 每條史實分「據／推斷／設」，有 locator，受 cutoff 規則約束 | `tests/history/*.py`（14 項） |

---

## Plan-mode 問答（濃縮實錄）

**代理：** 專案裡已有從 `index.html`（29 場、含秘辛／熱點／法院點簿）生成的 Godot 版，
但你附上的是 `template.html`（27 場，沒有那些擴充）。要哪一個做準？

**我：** 以 `template.html` 為準，重建 Godot 版；`index.html` 的擴充不要。

> 決定：重寫資料抽取器指向 `template.html`；移除 secrets / hotspots / ledger / gambles。
> 理由：交付物必須與你交的那個檔案一一對應，否則「一致」無法驗收。

---

**代理：** 網頁版本身要放上網，需要 Cloudflare 帳戶，wrangler 未登入。可以怎樣？

- 直接登入（OAuth，一次）
- 用臨時預覽帳戶（會過期）
- 你提供 API token

**我：** 我自己登入，等你部署。

> 決定：用 `wrangler login`（已授權）＋ Pages 專案 `blue-vase`。
> 代價：只可用 `npx wrangler pages ... --force` 建新專案一次，之後不可再用 `--force`。

---

**代理：** 34 MB 的 wasm 超過 Cloudflare 單檔 25 MiB 上限。三個方案：
(A) 壓成 gzip 存放、用 Worker 以原名回傳、前端解壓；
(B) 改用 R2；
(C) 不上 Cloudflare。

**我：** 選 A，不要多一個服務。

> 決定：`index.wasm.gz`（約 8 MB）＋ `_worker.js` ＋ `index.html` 內一段
> `DecompressionStream` shim。風險：Cloudflare 會剝掉 `Content-Encoding`，
> 所以 shim 以 gzip magic（`1f 8b`）判斷，不靠 header。

---

**代理：** 語音來自本機 `tts_server.py`，公開網頁連不到。要（i）關掉語音、
（ii）准許 `?voice=https://...` 指向外部伺服器，還是（iii）把 `say` 的聲音預先烘成檔案？

**我：** （i）＋（ii）；網頁版預設無聲，字幕照走。

> 決定：`?voice=` 有值才啟用；否則 `voice.available = false`，
> 由 `_run_sim` 用閱讀節奏（每句 1.1 秒＋字數）前進。

---

**代理：** 字體 23 MB，佔 PCK 三分之一。要子集化嗎？子集化後，玩家打出的罕用字可能變豆腐。

**我：** 要，但保留 GB2312＋Big5 常用字，寧可大少少。

> 決定：`tools/subset_font.py`：故事全文 ∪ GB2312 ∪ Big5 ∪ ASCII ∪ UI 符號 → 12.6 MB；
> 並用測試守住「故事每個字都在字體裡」（`test_font_has_every_glyph_the_story_needs`）。

---

## 架構（見 `docs/architecture.html`）

```
template.html ─┐
index.html ────┼─ tools/extract_godot_data.py ─► godot/data/{nodes,meta,map}.json + assets/plates
research/claims.json                                    │
                                                        ▼
                                        Godot 4.3 runtime（autoload Game）
                                   game.gd  lines.gd  main.gd  voice.gd  sound.gd
                                                        │  export-release Web
                                                        ▼
                        godot/build/web ─► build_pages.sh ─► godot/build/pages
                        （wasm→gz、_worker.js、_headers、index.html shim）
                                                        │  wrangler pages deploy
                                                        ▼
                                             https://blue-vase.pages.dev
```

測試分三層，各自守不同的東西：

| 層 | 工具 | 守什麼 |
|----|------|--------|
| 資料／史料 | pytest | 抽取器與資料同步、27 場圖完整性、字體覆蓋、據／推斷／設、locator、cutoff（1793-09-14） |
| 交付／前端 | vitest | Worker 的 25 MiB 繞道、shim 只插入一次、資料雙語、部署資料夾預算 |
| 遊玩 | Playwright | 瀏覽器載入無 error、鍵盤 1–9、走到廣州、中文切換、結局的史註可回望而場內不可 |

---

## 風險與對策

| 風險 | 對策 |
|------|------|
| `template.html` 被改動後資料漂移 | 抽取器每次改檔都重跑；`test_committed_data_matches_the_template` 會紅燈 |
| 無頭瀏覽器無 WebGL | Playwright 用 Chromium（SwiftShader），已實測通過 |
| 前端位元組與 header 不同步 | shim 以 magic bytes 判斷，不依賴 `Content-Encoding` |
| 把「設」的人物寫進史註 | 測試規定 設 的 `names` 不得出現在任何 `histNote` |
| 場景文本偷看了未來 | cutoff 測試掃描 `text/textZh` 的年份；1820 之後只淮出現在 `histNote` |

---

## 不在範圍內

- `index.html` 的秘辛、圖片熱點、法院點簿、宴會 3D。
- 原生 App（iOS/Android）打包。
- 語音伺服器的雲端部署（只留 `?voice=` 接口）。

---

## 封版 · Release freeze (2026-11-25)

**Live build:** <https://blue-vase.pages.dev> — Godot 4.3 web export, deployed from
`godot/build/pages` with `wrangler pages deploy`. `index.html` remains the legacy
single-file prototype and is kept only because the extractor and the parity tests
read it; the deployed game is `godot/`.

### The scope that ships

| In scope | Out of scope |
|---|---|
| 27 scenes, 57 choices, English and Chinese, matching `template.html` | The 29-scene `index.html` extensions: secrets, picture hotspots, the court ledger, gambles |
| Four counters (silver, face, favour, health), Day 52 deadline, three routes, six road events, four endings | An economy or battle simulation |
| Free-answer box: tone → in-character reply → one consequence → back to the line | An open-ended language model with no return path |
| Keyboard 1–9, language switch, map, references, optional voices | A cloud TTS service; `?voice=` only |
| Cloudflare Pages deployment inside the 25 MiB per-file cap | Native iOS/Android packages |
| Evidence register: 據 / 推斷 / 設, locator, cutoff 1793-09-14 | Claims after 1793 outside the retrospective end notes |

### Final-bug pass (what changed since the first deploy)

| Found | Fix | Guard |
|---|---|---|
| References panel kept a 640 px desktop card and lost its close button on a phone | Card and scroll area now size to the viewport | `tests/e2e/regressions.spec.mjs` → “the references panel fits a phone” |
| No way to dismiss the panel without the mouse | `Esc` closes the references panel and the footnote popup | same test |
| The page had no statement of setting, evidence grades or AI tools | About block at the foot of the references, in English and Chinese | reviewed in the final audit |
| Audit for dead buttons, `TODO` and raw JSON in the shipped UI | 0 dead buttons, 0 `TODO`, 0 raw JSON: the stage only renders prose; `?dev=1` exposes a test-only state object, not the interface | `npm test`, `npm run test:e2e`, `npm run audit:browser` |

### Release checklist

- [x] Scope locked in this file; not-in-scope list above.
- [x] Dead buttons, `TODO` and bare JSON audited and fixed.
- [x] About note (setting, 據／推斷／設, AI tools) in the references panel.
- [x] Secrets ignored: `.env`, `.dev.vars*`, key files; no key in the tree.
- [x] Large presentation binaries moved to `artifacts/`.
- [x] `python3 -m pytest tests -q` — 28 passed.
- [x] `npm run test:web` — 10 passed.
- [x] `npx playwright test` — 12 passed (1 new).
- [x] `godot --headless --path godot --script res://tests/selftest.gd` — passed.
- [x] `bash tools/build_pages.sh` — 29 MB deploy folder, every file under 25 MiB.
- [x] `wrangler pages deploy` — production etag matches the preview etag.
- [x] `node tools/browser_audit.mjs https://blue-vase.pages.dev` — 7 scenes, 0 console/page/HTTP errors.
- [x] `paper/design-paper.pdf` compiled from `paper/main.tex` (XeLaTeX + Biber, 6 pages).
- [x] `paper/design-paper-zh.pdf` compiled from `paper/main-zh.tex` (XeLaTeX + Biber, 5 pages).
- [x] Evidence table generated from `paper/evidence.csv`, never hand-typed.
