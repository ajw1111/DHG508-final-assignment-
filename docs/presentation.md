# 5 分鐘簡報 · DAIHUM Reslides

| 檔案 | 用途 |
|---|---|
| `slides-cycles.md` | 簡報源檔（Reslides / Slidev markdown，exhibit 主題） |
| `artifacts/presentations/The_Blue_Vase_Cycles.pptx` | 匯出的 PowerPoint（10 頁，附講稿） |
| `artifacts/presentations/The_Blue_Vase_Cycles.pdf` | 同一份的 PDF 備份 |
| `slides-assets/` | 圖：架構圖、MCP 截圖、手機前後對照 |
| `public/slides-assets/` | 同一批圖，供 Reslides 以 `/slides-assets/…` 取用 |

## 重新生成

```bash
# 預覽（熱重載）
node ../reslides/packages/slidev/bin/reslides.mjs slides-cycles.md --open

# 匯出 PowerPoint / PDF
node ../reslides/packages/slidev/bin/reslides.mjs export slides-cycles.md --format pptx \
  --executable-path "$HOME/Library/Caches/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-mac-arm64/chrome-headless-shell" \
  --output artifacts/presentations/The_Blue_Vase_Cycles.pptx
```

## 五分鐘節奏

| # | 內容 | 時間 |
|---|---|---|
| 1 | 封面：四個自動化循環 | 0:00–0:25 |
| 2 | 循環 1 · `/goal` 與 docs/plan.md 問答 | 0:25–1:00 |
| 3 | 循環 1 · 架構圖（五帶四閘） | 1:00–1:25 |
| 4 | 循環 2 · 四層測試（28 / 10 / 11 / 27） | 1:25–2:05 |
| 5 | 循環 2 · 據／推斷／設、locator、cutoff | 2:05–2:45 |
| 6 | 循環 3 · @playwright/mcp 與 headless 審查 | 2:45–3:20 |
| 7 | 循環 4 · 朋友 A：手機版面 | 3:20–3:55 |
| 8 | 循環 4 · 朋友 B：返回而不重複派數值 | 3:55–4:25 |
| 9 | 真實困難：25 MiB、pck cache、501 px | 4:25–4:55 |
| 10 | Live link 與謝辭 | 4:55–5:00 |

每頁的講稿在 PPTX 的備註欄（notes），與上表時間對應。

語言格式：英文在前、中文在後；中文一律使用書面語。
