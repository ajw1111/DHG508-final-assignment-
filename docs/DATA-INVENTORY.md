# The Blue Vase · Data Inventory ／ 資料清單

Every store of game data found on this machine: the two HTML builds, the Godot data, the recovered material, the research registers, the media, and the older builds that survive only in git.

本機上所有遊戲資料的出處：兩個 HTML 版本、Godot 資料、復原材料、研究登記冊、媒體，以及只存在於 git 的舊版本。

## 1 · Story data ／ 故事資料

| File 檔案 | Date 日期 | Scenes 場 | Choices 選項 | Tables 資料表 | Images 圖 | Size 大小 |
|---|---|---|---|---|---|---|
| `template.html` | 2026-10-27 | 27 | 57 | BONUS_POOLS 7, EVENTS 6, HEAR 21, KW 5, PANELKEY 11, REACT 7, REFLINKS 2, REFS 2, RROAD 7, SIMVOICE 7, SPEAK 5 | 11 | 3,531,089 B |
| `index.html` | 2026-11-25 | 29 | 69 | BONUS_POOLS 8, ENDING_BANDS 4, EVENTS 6, HEAR 21, HOTSPOTS 8, LEDGER_THRESHOLDS 4, LOCAL_LINES 3, PANELKEY 12, REACT 7, REFLINKS 2, REFS 2, SECRETS 6, SIMVOICE 13, SPEAK 5, STATS 4, TONE_WORDS 6 | 14 | 4,358,489 B |
| `template.recovered.html` | 2026-12-16 | 29 | 62 | BONUS_POOLS 7, ENDING_BANDS 4, EVENTS 6, HEAR 21, HOTSPOTS 8, KW 5, LEDGER_THRESHOLDS 4, LOCAL_LINES 3, PANELKEY 11, REACT 7, REFLINKS 2, REFS 2, RROAD 7, SECRETS 6, SIMVOICE 7, SPEAK 5, STATS 4, TONE_WORDS 6 | 11 | 3,556,785 B |

`template.html` carries the tone tables (`KW`, `REACT`, `RROAD`); `index.html` carries the seven later tables and two extra scenes; `template.recovered.html` is the prototype with those seven tables and both scenes put back.

## 2 · Everything else ／ 其餘資料

| Area 範圍 | Path 路徑 | What it holds 內容 | Size 大小 | Date 日期 |
|---|---|---|---|---|
| godot | `godot/data/nodes.json` | 27 scenes · 57 choices | 61,835 B | 2026-11-18 |
| godot | `godot/data/meta.json` | gifts 6 · refs 6 · plates 11 · voices 12 | 16,204 B | 2026-11-18 |
| godot | `godot/data/map.json` | 3 roads · 9 cities · 10 labels | 34,438 B | 2026-11-18 |
| recovered | `recovered/lost-data.json` | tables 7 · scenes 2 · revised 6 | 69,300 B | 2026-12-16 |
| research | `research/claims.json` | 14 claims (據 9, 設 3, 推斷 2) | 8,694 B | 2026-11-18 |
| research | `paper/evidence.csv` | 14 rows | 3,330 B | 2026-11-22 |
| server | `server.js` | 21 scene descriptions for the chat proxy | 15,762 B | 2026-11-25 |
| media | `godot/assets/plates` | 14 files · 2,652,694 B total | 2,652,694 B | 2026-11-18 |
| media | `godot/assets/fonts` | 1 files · 12,583,780 B total | 12,583,780 B | 2026-11-18 |
| media | `slides-assets` | 4 files · 1,963,666 B total | 1,963,666 B | 2026-11-18 |
| media | `public/img` | 7 files · 2,505,284 B total | 2,505,284 B | 2026-11-14 |
| media | `artifacts/presentations` | 8 files · 19,912,039 B total | 19,912,039 B | 2026-11-22 |
| git | `template.html` | historical blob 4e888e35 · 27 scenes · 57 choices | 0 B | 2026-10-27 |
| git | `index.html` | historical blob 685990fc · 29 scenes · 69 choices | 0 B | 2026-11-25 |
| git | `godot/data/nodes.json` | historical blob 781592db · 27 scenes | 0 B | 2026-11-18 |
| git | `index.html` | historical blob ad404ed4 · 29 scenes · 69 choices | 0 B | 2026-11-25 |
| git | `template.recovered.html` | historical blob f3e95c09 · 29 scenes · 62 choices | 0 B | 2026-12-16 |

## 3 · Catalogues written from this data ／ 由這些資料整理的目錄

| File 檔案 | What it is 內容 | Size 大小 |
|---|---|---|
| `DATA-LEDGER.md` | every data item of both builds, English then Chinese | 106,037 B |
| `docs/DATA-LEDGER.md` | the same file, kept in docs/ | 106,037 B |
| `docs/data-ledger.csv` | the same items as rows | 15,633 B |
| `docs/RECORD.md` | the build record, stage by stage, with dates | 27,845 B |
| `record/` | one dated file per build step | 51 files |
| `paper/evidence.csv` | the 14 historical claims and their locators | 3,330 B |
| `recovered/` | the data template.html lacked, exported on its own | 4 files |

## 4 · Consistency ／ 一致性

| Check 檢查 | Result 結果 |
|---|---|
| template.html scenes / choices | 27 / 57 |
| index.html scenes / choices | 29 / 69 |
| template.recovered.html scenes | 29 |
| godot/data/nodes.json scenes | 27 |
| template = godot (27 scenes) | yes |
| index − template | 2 scenes |

## 5 · Where each piece lives only once ／ 只出現一次的重要資料

| Data 資料 | Only in 只存在於 | Risk 風險 |
|---|---|---|
| Two scenes `countinghouse`, `macartneyQuay` | `index.html` (and `template.recovered.html`, `recovered/lost-data.json`) | reads fine; the Godot build has them only if you re-extract |
| Seven tables (hotspots, secrets, ledger, bands, stats, tone words, local lines) | `index.html` + `template.recovered.html` | not in the Godot build by design |
| Tone tables `KW`, `REACT`, `RROAD`, `SPEAK`, `SIMVOICE`, `HEAR`, `PANELKEY`, `REFS`, `REFLINKS` | `template.html` | the Godot build copies them into `lines.gd` / `meta.json` |
| The 職貢圖 portrait | `index.html` only (the prototype has a `{{PORTRAIT}}` slot) | `godot/assets/plates/portrait.jpg` is the copy to keep |
| 11 plates | both HTML builds and `godot/assets/plates` | safe, three copies |
| Chat-proxy scene blurbs | `server.js` | not used by the deployed web build |

## 6 · Older builds kept by git ／ git 內的舊版本

| Blob | Path | Contents |
|---|---|---|
| `4e888e35` | `template.html` | historical blob 4e888e35 · 27 scenes · 57 choices |
| `685990fc` | `index.html` | historical blob 685990fc · 29 scenes · 69 choices |
| `781592db` | `godot/data/nodes.json` | historical blob 781592db · 27 scenes |
| `ad404ed4` | `index.html` | historical blob ad404ed4 · 29 scenes · 69 choices |
| `f3e95c09` | `template.recovered.html` | historical blob f3e95c09 · 29 scenes · 62 choices |

`git show <blob>` prints any of them; nothing has been deleted from history.

