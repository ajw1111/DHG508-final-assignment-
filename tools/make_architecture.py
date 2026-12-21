#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Draw the project's architecture as one self-contained HTML page.

    python3 tools/make_architecture.py      ->  docs/architecture.html
"""

import html
import os

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, "docs", "architecture.html")

PAPER = "#efe4cc"
INK = "#2b2622"
INK2 = "#4a423a"
VERM = "#a63a2a"
JADE = "#355e4b"
INDIGO = "#2f5d84"
GOLD = "#8a6a1e"

W, H = 1320, 1000


def esc(text):
    return html.escape(text)


def box(x, y, w, h, title, lines, accent=INK, fill="#fffaf0", dashed=False):
    dash = ' stroke-dasharray="6 4"' if dashed else ""
    body = "".join(
        '<text x="%d" y="%d" font-size="12.5" fill="%s">%s</text>'
        % (x + 14, y + 34 + i * 17, INK2, esc(line))
        for i, line in enumerate(lines)
    )
    return (
        '<g>'
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="4" fill="{fill}" stroke="{accent}" '
        f'stroke-width="1.6"{dash}/>'
        f'<rect x="{x}" y="{y}" width="{w}" height="5" fill="{accent}" opacity=".85"/>'
        f'<text x="{x + 14}" y="{y + 22}" font-size="14" font-weight="700" fill="{accent}">{esc(title)}</text>'
        f"{body}</g>"
    )


def label(x, y, text, size=12, colour=INK, anchor="start", weight="400", italic=False):
    style = ' font-style="italic"' if italic else ""
    return (
        f'<text x="{x}" y="{y}" font-size="{size}" fill="{colour}" text-anchor="{anchor}" '
        f'font-weight="{weight}"{style}>{esc(text)}</text>'
    )


def arrow(x1, y1, x2, y2, colour=INK, dashed=False, curvy=False):
    dash = ' stroke-dasharray="5 4"' if dashed else ""
    if curvy:
        d = f"M{x1},{y1} C{x1},{(y1 + y2) / 2} {x2},{(y1 + y2) / 2} {x2},{y2}"
    else:
        d = f"M{x1},{y1} L{x2},{y2}"
    head = (
        f'<path d="M{x2 - 5},{y2 - 8} L{x2},{y2} L{x2 + 5},{y2 - 8} Z" fill="{colour}"/>'
    )
    return f'<path d="{d}" fill="none" stroke="{colour}" stroke-width="1.4"{dash}/>' + head


def band(y, title, sub=""):
    out = label(40, y, title, 13, INK2, weight="700")
    if sub:
        out += label(210, y, sub, 12, "#6a5f52", italic=True)
    return out


def build():
    parts = []
    parts.append(f'<svg viewBox="0 0 {W} {H}" width="100%" xmlns="http://www.w3.org/2000/svg" font-family="Palatino, Songti SC, STSong, serif">')
    parts.append(f'<rect width="{W}" height="{H}" fill="{PAPER}"/>')
    parts.append('<rect x="16" y="16" width="%d" height="%d" fill="none" stroke="%s" stroke-width="2"/>' % (W - 32, H - 32, INK))

    # title
    parts.append(label(40, 58, "The Blue Vase · 藍瓶貢使 — 系統架構 Architecture", 24, INK, weight="700"))
    parts.append(label(40, 82, "從一個單檔網頁遊戲，到可在瀏覽器遊玩、有測試守門的 Godot 專案", 13, INK2))

    # legend
    lx = 900
    parts.append(f'<rect x="{lx}" y="40" width="400" height="62" rx="4" fill="#fffaf0" stroke="{INK}" stroke-width="1"/>')
    parts.append(label(lx + 12, 60, "史料等級 · grades of evidence", 12, INK, weight="700"))
    for i, (grade, meaning, colour) in enumerate([
        ("據", "attested + locator", VERM),
        ("推斷", "inferred + basis", INDIGO),
        ("設", "dramatised · in-game", JADE),
    ]):
        parts.append(f'<rect x="{lx + 14 + i * 128}" y="68" width="16" height="16" rx="3" fill="{colour}"/>')
        parts.append(label(lx + 36 + i * 128, 81, grade, 12, INK, weight="700"))
        parts.append(label(lx + 36 + i * 128, 94, meaning, 9.5, INK2))

    # ---- sources
    parts.append(band(140, "1 · 原檔與研究", "sources of truth"))
    parts.append(box(40, 152, 250, 84, "index.html", ["29 場 · 69 選項 · 8 熱點", "6 秘辛 · 差遣 · 賭注（JS）"], VERM))
    parts.append(box(310, 152, 180, 84, "template.html", ["舊版 27 場", "終端機版仍讀此檔"], VERM, fill="#fbf3e6"))
    parts.append(box(510, 152, 250, 84, "research/claims.json", ["據 / 推斷 / 設 · locator · cutoff", "1793-09-14"], VERM))
    parts.append(box(780, 152, 260, 84, "cutoff 規則", ["場內 ≤ 1793-09-14", "史註可回望 1816 / 1839–42"], INK, fill="#f2ead9", dashed=True))

    # ---- extract
    parts.append(band(268, "2 · 抽取與整理", "extract & prepare"))
    parts.append(box(40, 280, 330, 84, "tools/extract_index_data.py", ["nodes / meta / map + 圖版", "及畫像；每次重跑覆寫"], GOLD))
    parts.append(box(390, 280, 240, 84, "tools/subset_font.py", ["23 MB → 12.6 MB", "GB2312 + Big5 + 故事全文"], GOLD))
    parts.append(box(650, 280, 300, 84, "tools/pages/patch_wasi.py", ["把 gzip 解壓 shim", "插進 index.html 一次"], GOLD))
    parts.append(arrow(165, 236, 165, 276))
    parts.append(arrow(400, 194, 300, 276))
    parts.append(arrow(635, 236, 505, 276))

    # ---- data
    parts.append(band(396, "3 · 資料層", "godot/data & assets"))
    parts.append(box(40, 408, 200, 84, "data/nodes.json", ["29 場 · 69 選項", "中英雙語 · sim 對白"], INDIGO))
    parts.append(box(250, 408, 210, 84, "data/meta.json", ["面板 · 圖版 · 說明", "參考 · 聲音 · 禮物"], INDIGO))
    parts.append(box(470, 408, 180, 84, "data/map.json", ["三路徑 · 9 城 · 10 標"], INDIGO))
    parts.append(box(660, 408, 170, 84, "assets/plates", ["12 圖版 + 畫像", "jpg / svg"], INDIGO))
    parts.append(box(840, 408, 200, 84, "assets/fonts", ["ArialUnicode 子集", "12.6 MB"], INDIGO))
    parts.append(arrow(205, 364, 150, 404))
    parts.append(arrow(510, 364, 480, 404))
    parts.append(arrow(800, 364, 760, 404))

    # ---- runtime
    parts.append(band(528, "4 · 執行時", "Godot 4.3 runtime"))
    parts.append(f'<rect x="40" y="540" width="980" height="190" rx="4" fill="#f7efdd" stroke="{INK}" stroke-width="1.6"/>')
    parts.append(box(58, 566, 300, 146, "autoload Game · scripts/game.gd", [
        "數值 · 選項 · 三條路 · 期限 52 日",
        "自由作答：語氣 → 反應 → 接回",
        "結局算術 185 / 140 / 95",
        "scripts/lines.gd：語氣、橋句、御帳回話",
    ], VERM, fill="#fffdf6"))
    parts.append(box(374, 566, 320, 146, "scripts/main.gd · 舞台", [
        "封印 · 日數 · 畫像 · 地圖 · 四條數值",
        "三種看法：第一人稱／鳥瞰／畫卷",
        "圖版 + 說明 · 正文 · 參考彈窗",
        "選項（含 1–9 鍵）· 自由作答格",
        "map_view.gd · plate_view.gd",
    ], JADE, fill="#fffdf6"))
    parts.append(box(704, 566, 300, 146, "voice.gd · sound.gd", [
        "voice：句句等聲——字幕跟住聲音",
        "tts_server.py（本機）或 ?voice=",
        "sound：鐘 · 點擊 · 銅錢 · 鑼 · 浪 · 市",
        "全部即時合成，無音檔",
    ], GOLD, fill="#fffdf6"))
    parts.append(arrow(140, 492, 140, 536))
    parts.append(arrow(560, 492, 520, 536))
    parts.append(arrow(930, 492, 880, 536))

    # ---- delivery
    parts.append(band(768, "5 · 交付", "build & deploy"))
    parts.append(box(40, 780, 290, 96, "tools/build_pages.sh", [
        "--export-release Web",
        "wasm → gzip（34 MB → 8 MB）",
        "copy worker + headers + shim",
    ], INK2))
    parts.append(box(350, 780, 300, 96, "godot/build/pages", [
        "index.html + shim · index.pck 21.7 MB",
        "index.wasm.gz 8 MB · _worker.js",
        "每個檔 < 25 MiB（Cloudflare 限制）",
    ], INK2))
    parts.append(box(670, 780, 370, 96, "Cloudflare Pages", [
        "wrangler pages deploy --project-name blue-vase-dev",
        "Worker：/index.wasm → wasm.gz（Content-Type: wasm）",
    ], VERM))
    parts.append(label(40, 900, "https://blue-vase-dev.pages.dev", 13, VERM, weight="700"))
    parts.append(label(40, 916, "公眾可玩 · 無需登入 · 深層連結 ?goto=endB&lang=zh", 11, INK2))
    parts.append(arrow(185, 730, 185, 776))
    parts.append(arrow(335, 828, 346, 828))
    parts.append(arrow(655, 828, 666, 828))

    # ---- tests column
    parts.append(f'<rect x="1080" y="188" width="214" height="640" rx="4" fill="#fbf6e8" stroke="{INK2}" stroke-width="1.2" stroke-dasharray="6 4"/>')
    parts.append(label(1092, 212, "測試守門 · gates", 13, INK, weight="700"))
    tests = [
        ("pytest · 32", ["史料邊界 14：據 需 locator", "推斷需 basis；設 不入史註", "cutoff：場內不得 >1793", "抽取器：資料與 index 同步", "交付 6：25 MiB 與 wasm.gz"]),
        ("vitest · 10", ["Worker 25 MiB 繞道", "shim 只插一次", "雙語資料完整性", "部署資料夾預算"]),
        ("Playwright · 14", ["零 console error", "鍵盤 1–9 推進", "走到廣州 · 中文切換", "結局史註可回望 1816", "賭注 · 秘辛 · 差遣"]),
        ("godot selftest", ["29 場走訪 · 69 選項", "結局四帶 · 語氣判讀", "海／陸兩路到 Dagu", "答案接回 · 禮物 · 死亡"]),
    ]
    y = 228
    for name, lines in tests:
        parts.append(box(1092, y, 190, 24 + 16.5 * len(lines), name, lines, INDIGO, fill="#fffdf6"))
        y += 40 + 16.5 * len(lines)
    parts.append(arrow(1076, 330, 1046, 330, INDIGO, dashed=True))
    parts.append(arrow(1076, 520, 1046, 520, INDIGO, dashed=True))
    parts.append(arrow(1076, 700, 1046, 700, INDIGO, dashed=True))

    # ---- footnote
    parts.append(label(40, 948, "回饋迴路：測試紅燈 → 修資料或程式 → build_pages.sh → 重新部署。"
                       "資料由 index.html 重抽，不手抄；史註與場內文字由 cutoff 測試分開。", 12, INK2, italic=True))
    parts.append('</svg>')
    body = "\n".join(parts)

    page = f"""<!DOCTYPE html>
<html lang="zh-Hant">
<head>
<meta charset="utf-8">
<title>The Blue Vase · 系統架構</title>
<style>
  html,body{{margin:0;padding:0;background:{PAPER};color:{INK};
    font-family:"Palatino","Songti SC","STSong",Georgia,serif}}
  main{{max-width:1360px;margin:0 auto;padding:18px}}
  footer{{padding:6px 26px 24px;color:{INK2};font-size:12.5px;line-height:1.7}}
  code{{font-family:"SF Mono",Menlo,monospace;font-size:12px;background:#f6efdd;padding:1px 5px;border-radius:3px}}
</style>
</head>
<body>
<main>
{body}
</main>
<footer>
  生成：<code>python3 tools/make_architecture.py</code>（本檔為純 SVG，無外部依賴，可直接列印）。
  五個帶：原檔 → 抽取 → 資料 → 執行時 → 交付；右欄是四套自動化測試，虛線指向它守住的層。
</footer>
</body>
</html>
"""
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as fh:
        fh.write(page)
    print("wrote", OUT)


if __name__ == "__main__":
    build()
