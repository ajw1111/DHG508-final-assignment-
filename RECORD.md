# The Blue Vase · 藍瓶貢使 — 完整建置記錄

由 2026-10-27 的原型，到 2026-12-16 的資料復原，逐步記錄每個階段、每個產物與每個數字。
所有日期取自檔案的修改時間或 git commit；所有數字取自檔案內容或當次測試輸出。

## 一頁總覽

| 日期 | 階段 | 主要產物 | 關鍵數字 |
|---|---|---|---|
| 2026-10-27 | 1 · 原型 | `template.html` | 27 場 · 57 選擇 · 3.53 MB |
| 2026-11-03–25 | 2 · 擴充版 | `index.html` | 29 場 · 69 選擇 · 4.36 MB |
| 2026-11-16–18 | 3 · Godot 移植 | `godot/` | 27 場 · 11 圖版 · 字體 12.6 MB |
| 2026-11-18 | 4 · 上線 | `blue-vase.pages.dev` | wasm 33.7 MiB → 8.0 MiB |
| 2026-11-18 | 5 · 測試 | pytest / vitest / Playwright | 28 / 10 / 11（其後 32 / 10 / 12） |
| 2026-11-18 | 6 · 回饋 | `regressions.spec.mjs` | 2 個修正 · 4 條回歸測試 |
| 2026-11-18 | 7 · 簡報 | `The_Blue_Vase_Cycles.pptx` | 10 頁 · 6.4 MB |
| 2026-11-22–25 | 8 · 凍結 | git + 論文 | 4 commits · 14 條史料 |
| 2026-12-16 | 9 · 終端與復原 | `template_game.py` · `template.recovered.html` | 32 測試 · +183 行資料 |
| 2026-12-21 | 10 · 改以 `index.html` 為本 | `godot/data/*` · `blue-vase-dev.pages.dev` | 29 場 · 69 選擇 · 32 / 10 / 13 測試 · selftest 29 場 |

專案目錄：`forbidden-city-game` · 記錄檔案 248 個 · 合計 107.2 MB。

## 1 · 原型 Prototype

| 日期 | 步驟 | 產物 | 指標 | 數值 | 依據 |
|---|---|---|---|---|---|
| 2026-10-27 | 寫成單檔網頁遊戲 | `template.html` | 大小 / 場次 / 選擇 | 3,531,089 B · 27 場 · 57 選擇 | 檔案日期 |
| 2026-10-27 | 四項數值、三條路線、六件禮物、六個路上事件、四個結局 | `template.html` | 規則 | 銀 500／面 50／眷 10／體 100 · 期限第 52 日 | 檔案內容 |
| 2026-10-30 | 網頁版啟動腳本 | `start.command` | 行數 | 1 個指令 | 檔案日期 |
| 2026-11-03 | 語音與翻譯伺服器（macOS say） | `tts_server.py` | 大小 | 22,470 B | 檔案日期 |
| 2026-11-04 | 十分鐘簡報（中／英） | `slides.md, slides-en.md` | 大小 | 19,621 B / 18,399 B | 檔案日期 |

## 2 · 擴充版 Expanded build

| 日期 | 步驟 | 產物 | 指標 | 數值 | 依據 |
|---|---|---|---|---|---|
| 2026-11-03 | 擴充遊戲：新增 2 場、7 個選擇、秘辛、熱點、法院點簿 | `index.html` | 場次 / 選擇 | 29 場 · 69 選擇 | 檔案內容 |
| 2026-11-11 | 簡報啟動腳本 | `start-reslides.command` | 行數 | 1 個指令 | 檔案日期 |
| 2026-11-25 | 擴充版定稿 | `index.html` | 大小 | 4,358,489 B（11-03 為 4,223,050 B） | 檔案日期 |
| 2026-11-25 | 擴充版新增的資料表 | `index.html` | 資料表 | 秘辛 6 · 熱點 8 · 點簿門檻 4 · 結局帶 4 · 數值表 · 語氣詞 · 在地對白 | 檔案內容 |
| 2026-11-25 | 對白與翻譯代理 | `server.js` | 大小 | 15,762 B | 檔案日期 |

## 3 · Godot 移植 Godot port

| 日期 | 步驟 | 產物 | 指標 | 數值 | 依據 |
|---|---|---|---|---|---|
| 2026-11-16 | 建立 Godot 專案 | `godot/project.godot` | 大小 | 872 B | 檔案日期 |
| 2026-11-17 | Godot 版啟動腳本 | `start-godot.command` | 行數 | 1 個指令 | 檔案日期 |
| 2026-11-18 00:02 | 移植版自我測試 | `godot/tests/selftest.gd` | 大小 | 10,700 B | 檔案日期 |
| 2026-11-18 10:28 | 由 template.html 重新抽取故事 | `godot/data/nodes.json` | 大小 / 場次 | 61,835 B · 27 場 · 57 選擇 | 檔案日期 |
| 2026-11-18 10:28 | 面板、圖版、說明、參考、聲音 | `godot/data/meta.json` | 大小 | 16,204 B | 檔案日期 |
| 2026-11-18 10:28 | 路線圖（折線） | `godot/data/map.json` | 大小 | 34,438 B · 3 條路 · 9 座城 | 檔案日期 |
| 2026-11-18 10:28 | 歷史圖版與職貢圖畫像 | `godot/assets/plates/` | 檔案 | 11 幅圖版 + 畫像 | 檔案日期 |
| 2026-11-18 10:41 | 規則層（數值、選項、路線、結局） | `godot/scripts/game.gd` | 大小 | 28,757 B | 檔案日期 |
| 2026-11-18 10:52 | 舞台（頁首、畫像、地圖、圖版、選項、參考） | `godot/scripts/main.gd` | 大小 | 44,980 B | 檔案日期 |
| 2026-11-18 10:52 | 自我測試結果 | `godot/tests/selftest.gd` | 場次 | 走訪 27 場 · 57 選擇 · 通過 | 測試輸出 |
| 2026-11-18 11:24 | 語音與字幕同步 | `godot/scripts/voice.gd` | 改動 | started / finished 事件 | 檔案日期 |
| 2026-11-18 11:36 | Web 匯出設定 | `godot/export_presets.cfg` | 大小 | 1,323 B | 檔案日期 |
| 2026-11-18 11:36 | 中文字體子集化 | `godot/assets/fonts/ArialUnicode.ttf` | 大小 | 23.3 MB → 12.6 MB | tools/subset_font.py |

## 4 · 上線 Deploy

| 日期 | 步驟 | 產物 | 指標 | 數值 | 依據 |
|---|---|---|---|---|---|
| 2026-11-18 11:41 | 建立 Cloudflare Pages 專案 `blue-vase` | `cloudflare` | 專案 | 1 個專案 | wrangler |
| 2026-11-18 12:05 | 一鍵部署腳本 | `tools/deploy_cloudflare.sh` | 大小 | 635 B | 檔案日期 |
| 2026-11-18 12:46 | 建立 Pages 資料夾（wasm 壓縮、Worker、解壓 shim） | `tools/build_pages.sh` | 大小 | 1,171 B | 檔案日期 |
| 2026-11-18 12:46 | 繞過 25 MiB 限制 | `index.wasm.gz` | 大小 | 33.7 MiB → 8.0 MiB | 建置輸出 |
| 2026-11-18 14:12 | 遊戲上線 | `blue-vase.pages.dev` | 網址 | https://blue-vase.pages.dev | 部署紀錄 |
| 2026-11-18 17:31 | 簡報上線 | `blue-vase-slides.pages.dev` | 網址 | https://blue-vase-slides.pages.dev | 部署紀錄 |

## 5 · 測試 Tests

| 日期 | 步驟 | 產物 | 指標 | 數值 | 依據 |
|---|---|---|---|---|---|
| 2026-11-18 12:07 | 登記每條史實 | `research/claims.json` | 條目 | 14 條 — 據 9 · 推斷 2 · 設 3 | 檔案內容 |
| 2026-11-18 12:08 | 抽取器與交付契約測試 | `tests/test_extractor.py` | 測試 | 8 | 檔案日期 |
| 2026-11-18 12:08 | Pages 契約測試 | `tests/test_pages_contract.py` | 測試 | 6 | 檔案日期 |
| 2026-11-18 13:57 | 無頭瀏覽器審查（7 場） | `tools/browser_audit.mjs` | 結果 | 7 場 · 0 主控台錯誤 · 0 HTTP 錯誤 | 執行輸出 |
| 2026-11-18 13:57 | MCP 瀏覽器循環 | `tools/mcp_audit.mjs` | 結果 | 25 個工具 · 2 條紀錄 · 0 錯誤 · 截圖 663 KB | 執行輸出 |
| 2026-11-18 13:59 | 生成架構圖 | `docs/architecture.html` | 大小 | 18,482 B | 檔案日期 |

## 6 · 回饋 Feedback

| 日期 | 步驟 | 產物 | 指標 | 數值 | 依據 |
|---|---|---|---|---|---|
| 2026-11-18 13:59 | 朋友 A：手機字太小 → 精簡版面 | `godot/scripts/main.gd` | 修正 | 設計寬 520 · 側欄收於 ☰ 之後 | feedback.md |
| 2026-11-18 14:09 | 朋友 B：無法返回 → 歷史與返回，且不重複派數值 | `godot/scripts/game.gd` | 修正 | 返回後聖眷仍為 20 | feedback.md |
| 2026-11-18 14:12 | 兩項修正的回歸測試 | `tests/e2e/regressions.spec.mjs` | 測試 | 4 條 | 檔案日期 |

## 7 · 簡報 Slides

| 日期 | 步驟 | 產物 | 指標 | 數值 | 依據 |
|---|---|---|---|---|---|
| 2026-11-18 15:51 | 簡報圖片（架構圖、MCP、手機前後） | `slides-assets/` | 檔案 | 4 張 · 2.0 MB | 檔案日期 |
| 2026-11-18 15:52 | 五分鐘簡報（先英後中） | `The_Blue_Vase_Cycles.pptx` | 大小 / 頁數 | 6.4 MB · 10 頁 · 10 頁講稿 | 檔案日期 |

## 8 · 凍結 Freeze

| 日期 | 步驟 | 產物 | 指標 | 數值 | 依據 |
|---|---|---|---|---|---|
| 2026-11-22 18:24 | 發佈 commit、設計論文、證據表 | `paper/evidence.csv` | 條目 | 14 條 — 據 9 · 推斷 2 · 設 3 | git b3c8f34 |
| 2026-11-23 23:16 | 計劃文件 | `docs/plan.md` | 大小 | 9,323 B | 檔案日期 |
| 2026-11-25 19:06 | 設計論文（英文／中文） | `paper/design-paper.pdf` | 大小 | 895,677 B / 1,169,552 B | 檔案日期 |
| 2026-11-25 19:08 | 最後 commit | `git` | commit 數 | 4 個：b3c8f34 · 7d3538b · b6cd208 · c27e5ee | git log |

## 9 · 終端版與復原 Terminal & recovery

| 日期 | 步驟 | 產物 | 指標 | 數值 | 依據 |
|---|---|---|---|---|---|
| 2026-12-16 12:04 | 由 template.html 直接以 Python 遊玩 | `template_game.py` | 大小 / 場次 | 32,245 B · 27 場 | 檔案日期 |
| 2026-12-16 12:04 | 終端版測試 | `tests/test_terminal_game.py` | 測試 | 4 | 檔案日期 |
| 2026-12-16 13:10 | 找回 template.html 缺少的資料 | `template.recovered.html` | 大小 | 3,556,785 B（+183 行，0 行刪改） | 檔案日期 |
| 2026-12-16 13:10 | 匯出復原資料 | `recovered/lost-data.json` | 大小 | 69,300 B | 檔案日期 |
| 2026-12-16 13:14 | 全套測試 | `pytest / vitest / playwright` | 測試 | 32 / 10 / 12 — 全部通過 | 執行輸出 |

## 數據總表

| 項目 | `template.html` | `index.html` | Godot 版 |
|---|---|---|---|
| 場次 | 27 | 29 | 27 |
| 選擇 | 57 | 69 | 57 |
| 秘密 | — | 6 | — |
| 圖片熱點 | — | 8 | — |
| 點簿門檻 / 結局帶 | — | 4 / 4 | — |
| 檔案大小 | 3,531,089 B | 4,358,489 B | pck 21.7 MB |

| 測試 | 數量 | 守什麼 |
|---|---|---|
| pytest | 32 | 史料邊界 14 · 抽取器 8 · 交付契約 6 · 終端版 4 |
| vitest | 10 | Worker 繞道 · shim 冪等 · 雙語資料 · 25 MiB 預算 |
| Playwright | 14 | 載入、鍵盤、中文、語音、手機、返回、參考面板、點簿與賭注、三種視角 |
| Godot selftest | 29 場 | 全場走訪、結局算術、語氣判讀、兩條路線、熱點／秘辛／差遣／賭注 |

## 部署

| 日期 | 網址 | 內容 |
|---|---|---|
| 2026-11-18 | https://blue-vase.pages.dev | 遊戲（Godot 4.3 web 匯出；2026-12-21 起為 29 場版） |
| 2026-12-21 | https://blue-vase-dev.pages.dev | 遊戲，29 場版（`index.html` 抽取，含秘辛、熱點、差遣、賭注、點簿） |
| 2026-11-18 | https://blue-vase-slides.pages.dev | 簡報（DAIHUM Reslides 靜態版） |

## 附錄 A · Git 歷史

| commit | 日期 | 說明 |
|---|---|---|
| `c27e5ee` | 2026-11-25 19:08 | Final pass: accurate AI wording, rebuilt export, refreshed audit |
| `b6cd208` | 2026-11-25 19:08 | Legacy prototype: three stage views and a keyless AI fallback |
| `7d3538b` | 2026-11-23 23:16 | Paper: add the Chinese edition (main-zh.tex, design-paper-zh.pdf) |
| `b3c8f34` | 2026-11-22 18:24 | Release: freeze The Blue Vase, add design paper and evidence table |

## 附錄 B · 檔案清單（按日期）

| 日期 | 檔案 | 大小 |
|---|---|---|
| 2026-10-27 05:57 | `template.html` | 3,531,089 B |
| 2026-10-30 00:11 | `start.command` | 150 B |
| 2026-11-03 12:22 | `tts_server.py` | 22,470 B |
| 2026-11-04 19:54 | `artifacts/presentations/The_Blue_Vase_Presentation.pdf` | 3,487,359 B |
| 2026-11-04 19:54 | `artifacts/presentations/The_Blue_Vase_Presentation_EN.pdf` | 1,813,883 B |
| 2026-11-04 19:54 | `artifacts/presentations/presentation-en.html` | 1,794,723 B |
| 2026-11-04 19:54 | `artifacts/presentations/presentation.html` | 1,794,367 B |
| 2026-11-04 19:55 | `artifacts/presentations/The_Blue_Vase_Presentation.pptx` | 842,836 B |
| 2026-11-04 19:55 | `artifacts/presentations/The_Blue_Vase_Presentation_EN.pptx` | 838,859 B |
| 2026-11-04 20:05 | `slides-en.md` | 18,399 B |
| 2026-11-04 20:05 | `slides.md` | 19,621 B |
| 2026-11-11 17:30 | `start-reslides.command` | 251 B |
| 2026-11-16 18:24 | `godot/project.godot` | 872 B |
| 2026-11-16 18:24 | `godot/scenes/Main.tscn` | 283 B |
| 2026-11-16 18:25 | `godot/.godot/.gdignore` | 1 B |
| 2026-11-16 18:25 | `godot/.godot/editor/Main.tscn-folding-4a24720ee5e787dbe30abc634fa3679d.cfg` | 105 B |
| 2026-11-16 18:25 | `godot/.godot/imported/plondon.jpg-eb3141fc080f804188af11cfa7074f70.ctex` | 1,486,754 B |
| 2026-11-16 18:25 | `godot/.godot/imported/plondon.jpg-eb3141fc080f804188af11cfa7074f70.md5` | 91 B |
| 2026-11-16 18:25 | `godot/.godot/imported/ptent_3.jpg-05882c51b879467de0cffcc8e3ed3c67.ctex` | 84,478 B |
| 2026-11-16 18:25 | `godot/.godot/imported/ptent_3.jpg-05882c51b879467de0cffcc8e3ed3c67.md5` | 91 B |
| 2026-11-16 18:25 | `godot/.godot/scene_groups_cache.cfg` | 0 B |
| 2026-11-17 20:34 | `start-godot.command` | 791 B |
| 2026-11-18 10:28 | `godot/assets/plates/pcourt.jpg` | 151,028 B |
| 2026-11-18 10:28 | `godot/assets/plates/peic_1.jpg` | 424,295 B |
| 2026-11-18 10:28 | `godot/assets/plates/peic_2.jpg` | 253,051 B |
| 2026-11-18 10:28 | `godot/assets/plates/pfactory.jpg` | 177,219 B |
| 2026-11-18 10:28 | `godot/assets/plates/pforts.jpg` | 176,331 B |
| 2026-11-18 10:28 | `godot/assets/plates/pgate.svg` | 1,796 B |
| 2026-11-18 10:28 | `godot/assets/plates/phill.jpg` | 223,745 B |
| 2026-11-18 10:28 | `godot/assets/plates/portrait.jpg` | 144,377 B |
| 2026-11-18 10:28 | `godot/assets/plates/proadc.jpg` | 205,143 B |
| 2026-11-18 10:28 | `godot/assets/plates/proadm.svg` | 2,967 B |
| 2026-11-18 10:28 | `godot/assets/plates/pship.jpg` | 135,070 B |
| 2026-11-18 10:28 | `godot/assets/plates/ptent_1.jpg` | 236,221 B |
| 2026-11-18 10:28 | `godot/assets/plates/ptent_2.jpg` | 342,241 B |
| 2026-11-18 10:28 | `godot/assets/plates/pyamen.jpg` | 179,210 B |
| 2026-11-18 10:28 | `godot/data/map.json` | 34,438 B |
| 2026-11-18 10:28 | `godot/data/meta.json` | 16,204 B |
| 2026-11-18 10:28 | `godot/data/nodes.json` | 61,835 B |
| 2026-11-18 10:28 | `tools/extract_godot_data.py` | 33,002 B |
| 2026-11-18 10:29 | `godot/scripts/lines.gd` | 20,121 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pcourt.jpg-ec68378d4df50a3e6f530c4ba4f12ba3.ctex` | 691,812 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pcourt.jpg-ec68378d4df50a3e6f530c4ba4f12ba3.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/peic_1.jpg-b726cf5d8730bcd3bf54ebf0448e35fe.ctex` | 1,600,300 B |
| 2026-11-18 10:32 | `godot/.godot/imported/peic_1.jpg-b726cf5d8730bcd3bf54ebf0448e35fe.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/peic_2.jpg-901696b06e33d5bbed8deb61ab291327.ctex` | 1,207,426 B |
| 2026-11-18 10:32 | `godot/.godot/imported/peic_2.jpg-901696b06e33d5bbed8deb61ab291327.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pfactory.jpg-26327ebcf0044a2aa34a6e65ff6c3405.ctex` | 781,158 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pfactory.jpg-26327ebcf0044a2aa34a6e65ff6c3405.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pforts.jpg-b6f9061ac7caedcd4d037cfab345a5ed.ctex` | 719,030 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pforts.jpg-b6f9061ac7caedcd4d037cfab345a5ed.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pgate.svg-721e08b66b9e71600a3b95bd6e389e7a.ctex` | 3,670 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pgate.svg-721e08b66b9e71600a3b95bd6e389e7a.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/phill.jpg-96fbe614c8b2daaf14706a31720ca8aa.ctex` | 898,834 B |
| 2026-11-18 10:32 | `godot/.godot/imported/phill.jpg-96fbe614c8b2daaf14706a31720ca8aa.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/portrait.jpg-1bc1804d083718dfc4b0d10a2e045da8.ctex` | 713,354 B |
| 2026-11-18 10:32 | `godot/.godot/imported/portrait.jpg-1bc1804d083718dfc4b0d10a2e045da8.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/proadc.jpg-90031fbbaf90593b0a9bd2b249dbfb06.ctex` | 840,250 B |
| 2026-11-18 10:32 | `godot/.godot/imported/proadc.jpg-90031fbbaf90593b0a9bd2b249dbfb06.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/proadm.svg-4ea17c2cfd95f1623e15dad390076d54.ctex` | 9,242 B |
| 2026-11-18 10:32 | `godot/.godot/imported/proadm.svg-4ea17c2cfd95f1623e15dad390076d54.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pship.jpg-1b733198e54b5f73977d0a360273f46e.ctex` | 516,664 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pship.jpg-1b733198e54b5f73977d0a360273f46e.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/ptent_1.jpg-f927ce50a902098cd3a11c18022f581a.ctex` | 1,154,462 B |
| 2026-11-18 10:32 | `godot/.godot/imported/ptent_1.jpg-f927ce50a902098cd3a11c18022f581a.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/ptent_2.jpg-078d2edf7edd81339882493c77e338a2.ctex` | 1,620,970 B |
| 2026-11-18 10:32 | `godot/.godot/imported/ptent_2.jpg-078d2edf7edd81339882493c77e338a2.md5` | 91 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pyamen.jpg-3f7883a0908162d996d5caf87d06001b.ctex` | 743,998 B |
| 2026-11-18 10:32 | `godot/.godot/imported/pyamen.jpg-3f7883a0908162d996d5caf87d06001b.md5` | 91 B |
| 2026-11-18 10:32 | `godot/assets/plates/pcourt.jpg.import` | 766 B |
| 2026-11-18 10:32 | `godot/assets/plates/peic_1.jpg.import` | 766 B |
| 2026-11-18 10:32 | `godot/assets/plates/peic_2.jpg.import` | 766 B |
| 2026-11-18 10:32 | `godot/assets/plates/pfactory.jpg.import` | 772 B |
| 2026-11-18 10:32 | `godot/assets/plates/pforts.jpg.import` | 766 B |
| 2026-11-18 10:32 | `godot/assets/plates/pgate.svg.import` | 860 B |
| 2026-11-18 10:32 | `godot/assets/plates/phill.jpg.import` | 762 B |
| 2026-11-18 10:32 | `godot/assets/plates/portrait.jpg.import` | 772 B |
| 2026-11-18 10:32 | `godot/assets/plates/proadc.jpg.import` | 766 B |
| 2026-11-18 10:32 | `godot/assets/plates/proadm.svg.import` | 862 B |
| 2026-11-18 10:32 | `godot/assets/plates/pship.jpg.import` | 763 B |
| 2026-11-18 10:32 | `godot/assets/plates/ptent_1.jpg.import` | 769 B |
| 2026-11-18 10:32 | `godot/assets/plates/ptent_2.jpg.import` | 768 B |
| 2026-11-18 10:32 | `godot/assets/plates/pyamen.jpg.import` | 766 B |
| 2026-11-18 10:38 | `godot/scripts/plate_view.gd` | 1,473 B |
| 2026-11-18 10:52 | `godot/tests/selftest.gd` | 10,700 B |
| 2026-11-18 10:54 | `godot/scripts/sound.gd` | 4,297 B |
| 2026-11-18 10:54 | `godot/tests/http.gd` | 613 B |
| 2026-11-18 11:19 | `godot/scripts/map_view.gd` | 4,322 B |
| 2026-11-18 11:25 | `godot/tests/voice.gd` | 1,199 B |
| 2026-11-18 11:35 | `godot/.godot/editor/export-4a24720ee5e787dbe30abc634fa3679d-Main.scn-folding-d3976e3a7279752532fdb1bcaaa9a2cf.cfg` | 49 B |
| 2026-11-18 11:36 | `artifacts/fonts/ArialUnicode-full.ttf` | 23,278,008 B |
| 2026-11-18 11:36 | `godot/assets/fonts/ArialUnicode.ttf` | 12,583,780 B |
| 2026-11-18 11:36 | `godot/export_presets.cfg` | 1,323 B |
| 2026-11-18 11:36 | `tools/fonts/charset.txt` | 38,596 B |
| 2026-11-18 11:37 | `godot/.godot/editor/ArialUnicode.ttf-365b2d9f05bcc44f2e3448fb6ab32cfa.fontdata-folding-c4ab3689ec66c0e71c0ca295d50ba7c5.cfg` | 49 B |
| 2026-11-18 11:37 | `godot/.godot/imported/ArialUnicode.ttf-365b2d9f05bcc44f2e3448fb6ab32cfa.fontdata` | 9,742,005 B |
| 2026-11-18 11:37 | `godot/.godot/imported/ArialUnicode.ttf-365b2d9f05bcc44f2e3448fb6ab32cfa.md5` | 91 B |
| 2026-11-18 11:37 | `godot/.godot/imported/index.apple-touch-icon.png-21031f526f7942c8019a62913b80e091.ctex` | 65,336 B |
| 2026-11-18 11:37 | `godot/.godot/imported/index.apple-touch-icon.png-21031f526f7942c8019a62913b80e091.md5` | 91 B |
| 2026-11-18 11:37 | `godot/.godot/imported/index.icon.png-a9d2f4f7433eeddc29dad75f5e7f8710.ctex` | 1,154,462 B |
| 2026-11-18 11:37 | `godot/.godot/imported/index.icon.png-a9d2f4f7433eeddc29dad75f5e7f8710.md5` | 91 B |
| 2026-11-18 11:37 | `godot/.godot/imported/index.png-7e97af7272d6fa0065ffc53e96463470.ctex` | 11,542 B |
| 2026-11-18 11:37 | `godot/.godot/imported/index.png-7e97af7272d6fa0065ffc53e96463470.md5` | 91 B |
| 2026-11-18 11:37 | `godot/assets/fonts/ArialUnicode.ttf.import` | 716 B |
| 2026-11-18 11:40 | `godot/.godot/imported/index.png-0b86b0789b7b698f16292d788f19c3c7.ctex` | 11,542 B |
| 2026-11-18 11:40 | `godot/.godot/imported/index.png-0b86b0789b7b698f16292d788f19c3c7.md5` | 91 B |
| 2026-11-18 11:41 | `.assetsignore` | 149 B |
| 2026-11-18 11:44 | `tools/pages/_worker.js` | 779 B |
| 2026-11-18 12:05 | `tools/deploy_cloudflare.sh` | 635 B |
| 2026-11-18 12:06 | `pytest.ini` | 65 B |
| 2026-11-18 12:06 | `tests/conftest.py` | 760 B |
| 2026-11-18 12:07 | `research/claims.json` | 8,694 B |
| 2026-11-18 12:07 | `tests/history/test_claims.py` | 5,127 B |
| 2026-11-18 12:07 | `tests/history/test_cutoff.py` | 2,676 B |
| 2026-11-18 12:08 | `tests/test_extractor.py` | 5,507 B |
| 2026-11-18 12:08 | `tests/test_pages_contract.py` | 2,740 B |
| 2026-11-18 12:09 | `playwright.config.mjs` | 520 B |
| 2026-11-18 12:09 | `tests/web/budget.test.mjs` | 1,994 B |
| 2026-11-18 12:09 | `tests/web/patch.test.mjs` | 1,393 B |
| 2026-11-18 12:09 | `tests/web/worker.test.mjs` | 1,830 B |
| 2026-11-18 12:09 | `vitest.config.mjs` | 166 B |
| 2026-11-18 12:31 | `docs/architecture.html` | 18,482 B |
| 2026-11-18 12:31 | `tools/make_architecture.py` | 10,575 B |
| 2026-11-18 12:45 | `tools/pages/voice.js` | 2,941 B |
| 2026-11-18 12:46 | `tools/build_pages.sh` | 1,171 B |
| 2026-11-18 12:46 | `tools/pages/patch_wasi.py` | 1,854 B |
| 2026-11-18 13:11 | `tools/pages/_headers` | 236 B |
| 2026-11-18 13:11 | `tools/serve_pages.mjs` | 2,040 B |
| 2026-11-18 13:20 | `godot/scripts/voice.gd` | 6,793 B |
| 2026-11-18 13:21 | `tests/e2e/game.spec.mjs` | 3,864 B |
| 2026-11-18 13:55 | `package-lock.json` | 91,067 B |
| 2026-11-18 13:57 | `tools/browser_audit.mjs` | 2,984 B |
| 2026-11-18 13:57 | `tools/mcp_audit.mjs` | 5,142 B |
| 2026-11-18 14:06 | `godot/scripts/game.gd` | 29,198 B |
| 2026-11-18 14:11 | `godot/README.md` | 9,497 B |
| 2026-11-18 14:11 | `package.json` | 1,089 B |
| 2026-11-18 14:12 | `docs/audit/mcp-audit.json` | 1,172 B |
| 2026-11-18 14:12 | `docs/audit/mcp-boot.png` | 663,121 B |
| 2026-11-18 15:50 | `docs/audit/phone-after.png` | 174,224 B |
| 2026-11-18 15:50 | `docs/audit/phone-before.png` | 276,566 B |
| 2026-11-18 15:51 | `slides-assets/architecture.png` | 849,755 B |
| 2026-11-18 15:51 | `slides-assets/mcp.png` | 663,121 B |
| 2026-11-18 15:51 | `slides-assets/phone-after.png` | 174,224 B |
| 2026-11-18 15:51 | `slides-assets/phone-before.png` | 276,566 B |
| 2026-11-18 17:24 | `artifacts/presentations/The_Blue_Vase_Cycles.pdf` | 2,954,861 B |
| 2026-11-18 17:24 | `artifacts/presentations/The_Blue_Vase_Cycles.pptx` | 6,385,151 B |
| 2026-11-22 18:06 | `docs/schematic.png` | 782,151 B |
| 2026-11-22 18:09 | `paper/evidence.csv` | 3,330 B |
| 2026-11-22 18:11 | `paper/evidence-table.tex` | 4,432 B |
| 2026-11-22 18:11 | `paper/make_evidence_table.py` | 4,396 B |
| 2026-11-22 18:13 | `tests/e2e/regressions.spec.mjs` | 3,654 B |
| 2026-11-22 18:19 | `docs/presentation.md` | 1,793 B |
| 2026-11-22 18:19 | `docs/user-feedback.md` | 4,032 B |
| 2026-11-22 18:19 | `research/feedback.md` | 751 B |
| 2026-11-22 18:19 | `slides-cycles.md` | 16,949 B |
| 2026-11-22 18:20 | `paper/schematic.png` | 782,151 B |
| 2026-11-22 18:22 | `docs/audit/about-panel.png` | 524,282 B |
| 2026-11-22 18:22 | `paper/references.bib` | 3,656 B |
| 2026-11-22 18:23 | `.gitignore` | 555 B |
| 2026-11-22 18:24 | `artifacts/README.md` | 861 B |
| 2026-11-22 18:24 | `tools/subset_font.py` | 2,464 B |
| 2026-11-23 23:16 | `docs/plan.md` | 9,323 B |
| 2026-11-25 18:50 | `server.js` | 15,762 B |
| 2026-11-25 18:56 | `index.html` | 4,358,489 B |
| 2026-11-25 19:05 | `godot/scripts/main.gd` | 57,946 B |
| 2026-11-25 19:05 | `paper/main-zh.tex` | 12,220 B |
| 2026-11-25 19:05 | `paper/main.tex` | 14,117 B |
| 2026-11-25 19:06 | `godot/.godot/editor/filesystem_cache8` | 2,714 B |
| 2026-11-25 19:06 | `godot/.godot/editor/project_metadata.cfg` | 149 B |
| 2026-11-25 19:06 | `godot/.godot/global_script_class_cache.cfg` | 142 B |
| 2026-11-25 19:06 | `godot/.godot/imported/index.png-84be9ae08b1abf3223088758c2d09822.ctex` | 11,542 B |
| 2026-11-25 19:06 | `godot/.godot/imported/index.png-84be9ae08b1abf3223088758c2d09822.md5` | 91 B |
| 2026-11-25 19:06 | `godot/.godot/uid_cache.bin` | 681 B |
| 2026-11-25 19:06 | `paper/design-paper-zh.pdf` | 1,169,552 B |
| 2026-11-25 19:06 | `paper/design-paper.pdf` | 895,677 B |
| 2026-11-25 19:06 | `paper/dhg508-overleaf.zip` | 778,808 B |
| 2026-11-25 19:07 | `docs/audit/scene-aud1.png` | 524,791 B |
| 2026-11-25 19:07 | `docs/audit/scene-canton.png` | 671,798 B |
| 2026-11-25 19:07 | `docs/audit/scene-dagu.png` | 574,711 B |
| 2026-11-25 19:07 | `docs/audit/scene-intro.png` | 716,468 B |
| 2026-11-25 19:07 | `docs/audit/scene-royalCourt.png` | 687,765 B |
| 2026-11-25 19:07 | `docs/audit/scene-viceroy.png` | 557,003 B |
| 2026-11-25 19:08 | `docs/audit/browser-audit.json` | 2,834 B |
| 2026-11-25 19:08 | `docs/audit/scene-endB.png` | 540,277 B |
| 2026-12-16 12:04 | `template_game.py` | 32,245 B |
| 2026-12-16 12:04 | `tests/test_terminal_game.py` | 1,707 B |
| 2026-12-16 12:05 | `README.md` | 20,683 B |
| 2026-12-16 13:10 | `recovered/REPORT.md` | 1,524 B |
| 2026-12-16 13:10 | `recovered/lost-data.json` | 69,300 B |
| 2026-12-16 13:10 | `recovered/lost-scenes.md` | 3,239 B |
| 2026-12-16 13:10 | `recovered/lost-tables.md` | 5,734 B |
| 2026-12-16 13:10 | `template.recovered.html` | 3,556,785 B |
| 2026-12-16 13:10 | `tools/recover_template_data.py` | 10,624 B |
| 2026-12-16 13:17 | `docs/record.html` | 37,269 B |
| 2026-12-16 13:38 | `docs/RECORD.md` | 24,424 B |
| 2026-12-16 13:38 | `docs/record.csv` | 6,845 B |
| 2026-12-16 13:38 | `record/2026-10-27-01-template.md` | 787 B |
| 2026-12-16 13:38 | `record/2026-10-27-02-template.md` | 970 B |
| 2026-12-16 13:38 | `record/2026-10-30-03-start.md` | 728 B |
| 2026-12-16 13:38 | `record/2026-11-03-04-tts-server.md` | 744 B |
| 2026-12-16 13:38 | `record/2026-11-03-06-index.md` | 884 B |
| 2026-12-16 13:38 | `record/2026-11-04-05-slides.md` | 848 B |
| 2026-12-16 13:38 | `record/2026-11-11-09-start-reslides.md` | 751 B |
| 2026-12-16 13:38 | `record/2026-11-16-11-project.md` | 736 B |
| 2026-12-16 13:38 | `record/2026-11-17-12-start-godot.md` | 754 B |
| 2026-12-16 13:38 | `record/2026-11-18-13-selftest.md` | 774 B |
| 2026-12-16 13:38 | `record/2026-11-18-14-nodes.md` | 886 B |
| 2026-12-16 13:38 | `record/2026-11-18-15-meta.md` | 791 B |
| 2026-12-16 13:38 | `record/2026-11-18-16-map.md` | 822 B |
| 2026-12-16 13:38 | `record/2026-11-18-17-plates.md` | 798 B |
| 2026-12-16 13:38 | `record/2026-11-18-18-game.md` | 810 B |
| 2026-12-16 13:38 | `record/2026-11-18-19-main.md` | 838 B |
| 2026-12-16 13:38 | `record/2026-11-18-20-voice.md` | 825 B |
| 2026-12-16 13:38 | `record/2026-11-18-21-export-presets.md` | 765 B |
| 2026-12-16 13:38 | `record/2026-11-18-22-arialunicode.md` | 883 B |
| 2026-12-16 13:38 | `record/2026-11-18-23-selftest.md` | 864 B |
| 2026-12-16 13:38 | `record/2026-11-18-24-cloudflare.md` | 783 B |
| 2026-12-16 13:38 | `record/2026-11-18-25-deploy-cloudflare.md` | 755 B |
| 2026-12-16 13:38 | `record/2026-11-18-26-build-pages.md` | 845 B |
| 2026-12-16 13:38 | `record/2026-11-18-27-index-wasm.md` | 789 B |
| 2026-12-16 13:38 | `record/2026-11-18-28-blue-vase-pages.md` | 824 B |
| 2026-12-16 13:38 | `record/2026-11-18-29-blue-vase-slides-pages.md` | 844 B |
| 2026-12-16 13:38 | `record/2026-11-18-30-claims.md` | 863 B |
| 2026-12-16 13:38 | `record/2026-11-18-31-test-extractor.md` | 766 B |
| 2026-12-16 13:38 | `record/2026-11-18-32-test-pages-contract.md` | 761 B |
| 2026-12-16 13:38 | `record/2026-11-18-33-browser-audit.md` | 902 B |
| 2026-12-16 13:38 | `record/2026-11-18-34-mcp-audit.md` | 897 B |
| 2026-12-16 13:38 | `record/2026-11-18-35-architecture.md` | 731 B |
| 2026-12-16 13:38 | `record/2026-11-18-36-main.md` | 889 B |
| 2026-12-16 13:38 | `record/2026-11-18-37-game.md` | 897 B |
| 2026-12-16 13:38 | `record/2026-11-18-38-regressions-spec.md` | 783 B |
| 2026-12-16 13:38 | `record/2026-11-18-39-slides-assets.md` | 835 B |
| 2026-12-16 13:38 | `record/2026-11-18-40-the-blue-vase-cycles.md` | 904 B |
| 2026-12-16 13:38 | `record/2026-11-22-41-evidence.md` | 876 B |
| 2026-12-16 13:38 | `record/2026-11-23-42-plan.md` | 707 B |
| 2026-12-16 13:38 | `record/2026-11-25-07-index.md` | 794 B |
| 2026-12-16 13:38 | `record/2026-11-25-08-index.md` | 1,016 B |
| 2026-12-16 13:38 | `record/2026-11-25-10-server.md` | 732 B |
| 2026-12-16 13:38 | `record/2026-11-25-43-design-paper.md` | 803 B |
| 2026-12-16 13:38 | `record/2026-11-25-44-git.md` | 824 B |
| 2026-12-16 13:38 | `record/2026-12-16-45-template-game.md` | 890 B |
| 2026-12-16 13:38 | `record/2026-12-16-46-test-terminal-game.md` | 812 B |
| 2026-12-16 13:38 | `record/2026-12-16-47-template-recovered.md` | 952 B |
| 2026-12-16 13:38 | `record/2026-12-16-48-lost-data.md` | 825 B |
| 2026-12-16 13:38 | `record/2026-12-16-49-playwright.md` | 805 B |
| 2026-12-16 13:38 | `record/README.md` | 9,974 B |
| 2026-12-16 13:38 | `record/index.csv` | 7,298 B |
| 2026-12-16 13:39 | `tools/make_record.py` | 19,218 B |


## 2026-12-21 · the Godot build moves to `index.html`

The shipped Godot project is now extracted from `index.html` by
`tools/extract_index_data.py` instead of from the 27-scene `template.html`.

| 項目 | 之前 | 現在 |
|---|---|---|
| 場次 / 選擇 | 27 / 57 | 29 / 69 |
| 秘辛 | 不支援 | 6，`find_secret` 每次 +2 聖眷 |
| 圖片熱點 | 不支援 | 8，只在第一次給效果／秘辛 |
| 差遣 | 不支援 | 4 場可差遣同伴，花一日或銀兩 |
| 賭注 | 不支援 | 3 處旁注賭注，勝算與代價先講明，只擲一次 |
| 條件對白 | 不支援 | 4 場 `simIf`，聖眷／面子／叩首／馬戛爾尼簽名 |
| 三種視角 | 只有歷史圖版 | 御前、東印度公司、衙門、御帳各有第一人稱／鳥瞰／畫卷，預設第一人稱 |
| 對白與聲音 | 中文台詞會被語音等待卡住；無中文聲則啞 | 語音已結束就不再乾等；無中文聲時改讀英文；圖版下加字幕條 |
| 說話者位置 | 第一人稱只見景，不知誰在講 | 說話者身上畫虛線圈與名字（index 的 `fpFig.speaking`） |
| 蒲若神父 | 在倫敦、廣州被差遣 | 倫敦改鄧達斯書吏、廣州改通事；神父移到熱河 |
| 點簿 | 不支援 | 四項數值的下一個門檻與聖裁分數 |
| 結局帶 | 寫死 185/140/95 | 由 `meta.endingBands` 讀取 |

驗收（2026-12-21 實測）：

| 檢查 | 結果 |
|---|---|
| `python3 -m pytest tests -q` | 32 passed |
| `npx vitest run` | 10 passed |
| `npx playwright test` | 14 passed |
| `godot --headless --script res://tests/selftest.gd` | 29 場 · 69 選擇 · PASSED |
| 線上 `https://blue-vase-dev.pages.dev/?dev=1` | 開場載入，`secrets_total=6`，旁注賭注只結算一次，三種視角可切換 |

Redirect: <https://blue-vase-dev.pages.dev> (the "dev" link) and <https://blue-vase.pages.dev> both
serve this build.
