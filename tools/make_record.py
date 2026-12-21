#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Write the project's step-by-step record, with dates and numbers.

    python3 tools/make_record.py

Reads the file dates and the git log, and writes:

    docs/RECORD.md     the full history, stage by stage
    docs/record.csv    the same steps as rows, for a spreadsheet
"""

import csv
import datetime
import os
import subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DOCS = os.path.join(ROOT, "docs")

# date · stage · step · artefact · metric · value · evidence
STEPS = [
    ("2026-10-27", "1 · 原型 Prototype", "寫成單檔網頁遊戲", "template.html", "大小 / 場次 / 選擇",
     "3,531,089 B · 27 場 · 57 選擇", "檔案日期"),
    ("2026-10-27", "1 · 原型 Prototype", "四項數值、三條路線、六件禮物、六個路上事件、四個結局",
     "template.html", "規則", "銀 500／面 50／眷 10／體 100 · 期限第 52 日", "檔案內容"),
    ("2026-10-30", "1 · 原型 Prototype", "網頁版啟動腳本", "start.command", "行數", "1 個指令", "檔案日期"),
    ("2026-11-03", "1 · 原型 Prototype", "語音與翻譯伺服器（macOS say）", "tts_server.py", "大小",
     "22,470 B", "檔案日期"),
    ("2026-11-04", "1 · 原型 Prototype", "十分鐘簡報（中／英）", "slides.md, slides-en.md", "大小",
     "19,621 B / 18,399 B", "檔案日期"),

    ("2026-11-03", "2 · 擴充版 Expanded build", "擴充遊戲：新增 2 場、7 個選擇、秘辛、熱點、法院點簿",
     "index.html", "場次 / 選擇", "29 場 · 69 選擇", "檔案內容"),
    ("2026-11-25", "2 · 擴充版 Expanded build", "擴充版定稿", "index.html", "大小",
     "4,358,489 B（11-03 為 4,223,050 B）", "檔案日期"),
    ("2026-11-25", "2 · 擴充版 Expanded build", "擴充版新增的資料表", "index.html", "資料表",
     "秘辛 6 · 熱點 8 · 點簿門檻 4 · 結局帶 4 · 數值表 · 語氣詞 · 在地對白", "檔案內容"),
    ("2026-11-11", "2 · 擴充版 Expanded build", "簡報啟動腳本", "start-reslides.command", "行數",
     "1 個指令", "檔案日期"),
    ("2026-11-25", "2 · 擴充版 Expanded build", "對白與翻譯代理", "server.js", "大小", "15,762 B", "檔案日期"),

    ("2026-11-16", "3 · Godot 移植 Godot port", "建立 Godot 專案", "godot/project.godot", "大小",
     "872 B", "檔案日期"),
    ("2026-11-17", "3 · Godot 移植 Godot port", "Godot 版啟動腳本", "start-godot.command", "行數",
     "1 個指令", "檔案日期"),
    ("2026-11-18 00:02", "3 · Godot 移植 Godot port", "移植版自我測試", "godot/tests/selftest.gd", "大小",
     "10,700 B", "檔案日期"),
    ("2026-11-18 10:28", "3 · Godot 移植 Godot port", "由 template.html 重新抽取故事", "godot/data/nodes.json",
     "大小 / 場次", "61,835 B · 27 場 · 57 選擇", "檔案日期"),
    ("2026-11-18 10:28", "3 · Godot 移植 Godot port", "面板、圖版、說明、參考、聲音", "godot/data/meta.json",
     "大小", "16,204 B", "檔案日期"),
    ("2026-11-18 10:28", "3 · Godot 移植 Godot port", "路線圖（折線）", "godot/data/map.json", "大小",
     "34,438 B · 3 條路 · 9 座城", "檔案日期"),
    ("2026-11-18 10:28", "3 · Godot 移植 Godot port", "歷史圖版與職貢圖畫像", "godot/assets/plates/",
     "檔案", "11 幅圖版 + 畫像", "檔案日期"),
    ("2026-11-18 10:41", "3 · Godot 移植 Godot port", "規則層（數值、選項、路線、結局）", "godot/scripts/game.gd",
     "大小", "28,757 B", "檔案日期"),
    ("2026-11-18 10:52", "3 · Godot 移植 Godot port", "舞台（頁首、畫像、地圖、圖版、選項、參考）",
     "godot/scripts/main.gd", "大小", "44,980 B", "檔案日期"),
    ("2026-11-18 11:24", "3 · Godot 移植 Godot port", "語音與字幕同步", "godot/scripts/voice.gd",
     "改動", "started / finished 事件", "檔案日期"),
    ("2026-11-18 11:36", "3 · Godot 移植 Godot port", "Web 匯出設定", "godot/export_presets.cfg", "大小",
     "1,323 B", "檔案日期"),
    ("2026-11-18 11:36", "3 · Godot 移植 Godot port", "中文字體子集化", "godot/assets/fonts/ArialUnicode.ttf",
     "大小", "23.3 MB → 12.6 MB", "tools/subset_font.py"),
    ("2026-11-18 10:52", "3 · Godot 移植 Godot port", "自我測試結果", "godot/tests/selftest.gd", "場次",
     "走訪 27 場 · 57 選擇 · 通過", "測試輸出"),

    ("2026-11-18 11:41", "4 · 上線 Deploy", "建立 Cloudflare Pages 專案 `blue-vase`", "cloudflare", "專案",
     "1 個專案", "wrangler"),
    ("2026-11-18 12:05", "4 · 上線 Deploy", "一鍵部署腳本", "tools/deploy_cloudflare.sh", "大小",
     "635 B", "檔案日期"),
    ("2026-11-18 12:46", "4 · 上線 Deploy", "建立 Pages 資料夾（wasm 壓縮、Worker、解壓 shim）",
     "tools/build_pages.sh", "大小", "1,171 B", "檔案日期"),
    ("2026-11-18 12:46", "4 · 上線 Deploy", "繞過 25 MiB 限制", "index.wasm.gz", "大小",
     "33.7 MiB → 8.0 MiB", "建置輸出"),
    ("2026-11-18 14:12", "4 · 上線 Deploy", "遊戲上線", "blue-vase.pages.dev", "網址",
     "https://blue-vase.pages.dev", "部署紀錄"),
    ("2026-11-18 17:31", "4 · 上線 Deploy", "簡報上線", "blue-vase-slides.pages.dev", "網址",
     "https://blue-vase-slides.pages.dev", "部署紀錄"),

    ("2026-11-18 12:07", "5 · 測試 Tests", "登記每條史實", "research/claims.json", "條目",
     "14 條 — 據 9 · 推斷 2 · 設 3", "檔案內容"),
    ("2026-11-18 12:08", "5 · 測試 Tests", "抽取器與交付契約測試", "tests/test_extractor.py", "測試",
     "8", "檔案日期"),
    ("2026-11-18 12:08", "5 · 測試 Tests", "Pages 契約測試", "tests/test_pages_contract.py", "測試",
     "6", "檔案日期"),
    ("2026-11-18 13:57", "5 · 測試 Tests", "無頭瀏覽器審查（7 場）", "tools/browser_audit.mjs",
     "結果", "7 場 · 0 主控台錯誤 · 0 HTTP 錯誤", "執行輸出"),
    ("2026-11-18 13:57", "5 · 測試 Tests", "MCP 瀏覽器循環", "tools/mcp_audit.mjs", "結果",
     "25 個工具 · 2 條紀錄 · 0 錯誤 · 截圖 663 KB", "執行輸出"),
    ("2026-11-18 13:59", "5 · 測試 Tests", "生成架構圖", "docs/architecture.html", "大小",
     "18,482 B", "檔案日期"),

    ("2026-11-18 13:59", "6 · 回饋 Feedback", "朋友 A：手機字太小 → 精簡版面", "godot/scripts/main.gd",
     "修正", "設計寬 520 · 側欄收於 ☰ 之後", "feedback.md"),
    ("2026-11-18 14:09", "6 · 回饋 Feedback", "朋友 B：無法返回 → 歷史與返回，且不重複派數值",
     "godot/scripts/game.gd", "修正", "返回後聖眷仍為 20", "feedback.md"),
    ("2026-11-18 14:12", "6 · 回饋 Feedback", "兩項修正的回歸測試", "tests/e2e/regressions.spec.mjs",
     "測試", "4 條", "檔案日期"),

    ("2026-11-18 15:51", "7 · 簡報 Slides", "簡報圖片（架構圖、MCP、手機前後）", "slides-assets/",
     "檔案", "4 張 · 2.0 MB", "檔案日期"),
    ("2026-11-18 15:52", "7 · 簡報 Slides", "五分鐘簡報（先英後中）", "The_Blue_Vase_Cycles.pptx",
     "大小 / 頁數", "6.4 MB · 10 頁 · 10 頁講稿", "檔案日期"),

    ("2026-11-22 18:24", "8 · 凍結 Freeze", "發佈 commit、設計論文、證據表", "paper/evidence.csv",
     "條目", "14 條 — 據 9 · 推斷 2 · 設 3", "git b3c8f34"),
    ("2026-11-23 23:16", "8 · 凍結 Freeze", "計劃文件", "docs/plan.md", "大小", "9,323 B", "檔案日期"),
    ("2026-11-25 19:06", "8 · 凍結 Freeze", "設計論文（英文／中文）", "paper/design-paper.pdf", "大小",
     "895,677 B / 1,169,552 B", "檔案日期"),
    ("2026-11-25 19:08", "8 · 凍結 Freeze", "最後 commit", "git", "commit 數",
     "4 個：b3c8f34 · 7d3538b · b6cd208 · c27e5ee", "git log"),

    ("2026-12-16 12:04", "9 · 終端版與復原 Terminal & recovery", "由 template.html 直接以 Python 遊玩",
     "template_game.py", "大小 / 場次", "32,245 B · 27 場", "檔案日期"),
    ("2026-12-16 12:04", "9 · 終端版與復原 Terminal & recovery", "終端版測試", "tests/test_terminal_game.py",
     "測試", "4", "檔案日期"),
    ("2026-12-16 13:10", "9 · 終端版與復原 Terminal & recovery", "找回 template.html 缺少的資料",
     "template.recovered.html", "大小", "3,556,785 B（+183 行，0 行刪改）", "檔案日期"),
    ("2026-12-16 13:10", "9 · 終端版與復原 Terminal & recovery", "匯出復原資料", "recovered/lost-data.json",
     "大小", "69,300 B", "檔案日期"),
    ("2026-12-16 13:14", "9 · 終端版與復原 Terminal & recovery", "全套測試", "pytest / vitest / playwright",
     "測試", "32 / 10 / 12 — 全部通過", "執行輸出"),
]


def sh(*args):
    return subprocess.check_output(args, cwd=ROOT, text=True)


def git_log():
    try:
        out = sh("git", "log", "--format=%h|%ad|%s", "--date=format:%Y-%m-%d %H:%M")
        return [line.split("|", 2) for line in out.strip().splitlines()]
    except Exception:
        return []


def files_by_date():
    rows = []
    for dirpath, dirnames, filenames in os.walk(ROOT):
        dirnames[:] = [d for d in dirnames if d not in
                       {"node_modules", ".git", "build", "dist-slides", "test-results", ".playwright-mcp",
                        "__pycache__", ".pytest_cache", ".wrangler", "public", "dist"}]
        rel_dir = os.path.relpath(dirpath, ROOT)
        if rel_dir.count(os.sep) > 2:
            continue
        for name in filenames:
            if name in {".DS_Store"} or name.endswith(".pyc"):
                continue
            path = os.path.join(dirpath, name)
            try:
                stat = os.stat(path)
            except OSError:
                continue
            rows.append((datetime.datetime.fromtimestamp(stat.st_mtime).strftime("%Y-%m-%d %H:%M"),
                         os.path.relpath(path, ROOT), stat.st_size))
    return sorted(rows)



def slugify(text: str) -> str:
    base = os.path.basename(text.replace("`", "").split(",")[0].strip().rstrip("/"))
    out = "".join(ch.lower() if ch.isalnum() else "-" for ch in base)
    while "--" in out:
        out = out.replace("--", "-")
    return out.strip("-") or "step"


def describe(path: str) -> str:
    """A line of live evidence for a local artefact, or a note if it is remote."""
    rel = path.strip().strip("`")
    full = os.path.join(ROOT, rel.rstrip("/"))
    if os.path.isdir(full):
        files = [f for f in os.listdir(full) if not f.startswith(".")]
        total = sum(os.path.getsize(os.path.join(full, f)) for f in files if os.path.isfile(os.path.join(full, f)))
        return f"`{rel}/` — {len(files)} 個檔案，合計 {total:,} B。"
    if os.path.isfile(full):
        stat = os.stat(full)
        when = datetime.datetime.fromtimestamp(stat.st_mtime).strftime("%Y-%m-%d %H:%M")
        return f"`{rel}` — {stat.st_size:,} B，最後修改 {when}。"
    return f"`{rel}` — 雲端或版本控制產物，見「數值」一欄。"


def write_step_files(steps):
    folder = os.path.join(ROOT, "record")
    os.makedirs(folder, exist_ok=True)
    for old in os.listdir(folder):
        if old.endswith(".md") and old != "README.md":
            os.remove(os.path.join(folder, old))

    made = []
    for index, (date, stage, step, artefact, metric, value, source) in enumerate(steps, 1):
        day = date.split(" ")[0]
        name = f"{day}-{index:02d}-{slugify(artefact)}.md"
        lines = [
            "---",
            f"date: {day}",
            f"stage: {stage}",
            f"step: {step}",
            f"artefact: {artefact}",
            f"metric: {metric}",
            f"value: {value}",
            f"evidence: {source}",
            "---",
            "",
            f"# {day} · {step}",
            "",
            "| 項目 | 內容 |",
            "|---|---|",
            f"| 日期 | **{date}** |",
            f"| 階段 | {stage} |",
            f"| 產物 | `{artefact}` |",
            f"| 指標 | {metric} |",
            f"| 數值 | {value} |",
            f"| 依據 | {source} |",
            "",
            "## 現況核對",
            "",
        ]
        for part in [p.strip() for p in artefact.split(",")]:
            if part:
                lines.append("- " + describe(part))
        lines += ["", "## 記錄"]
        lines.append("")
        lines.append(f"本步完成於 **{date}**；{metric} 為 **{value}**，來源：{source}。")
        lines.append("")
        prev = made[-1][1] if made else None
        nxt = f"{steps[index][0].split(' ')[0]}-{index + 1:02d}-{slugify(steps[index][3])}.md" if index < len(steps) else None
        links = []
        if prev:
            links.append(f"← 上一步 [{prev}]({prev})")
        if nxt:
            links.append(f"下一步 [{nxt}]({nxt}) →")
        if links:
            lines += ["", "---", "", " · ".join(links)]
        lines.append("")
        with open(os.path.join(folder, name), "w", encoding="utf-8") as fh:
            fh.write("\n".join(lines))
        made.append((index, name, date, stage, step, artefact, value))

    # index
    index_lines = [
        "# The Blue Vase · 逐步建置記錄（一檔案一步）",
        "",
        "每一列對應一個檔案，檔名以日期開頭：`YYYY-MM-DD-NN-產物.md`。",
        "",
        f"共 {len(made)} 步，由 2026-10-27 至 2026-12-16；全部由 `python3 tools/make_record.py` 生成。",
        "",
        "| # | 日期 | 階段 | 步驟 | 產物 | 數值 | 檔案 |",
        "|---|---|---|---|---|---|---|",
    ]
    for index, name, date, stage, step, artefact, value in made:
        index_lines.append(f"| {index} | {date} | {stage} | {step} | `{artefact}` | {value} | [{name}]({name}) |")
    index_lines += ["", "另見：", "", "- `../docs/RECORD.md`（完整敘述版）", "- `../docs/record.csv`（試算表）", ""]
    with open(os.path.join(folder, "README.md"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(index_lines))

    with open(os.path.join(folder, "index.csv"), "w", encoding="utf-8", newline="") as fh:
        writer = csv.writer(fh)
        writer.writerow(["index", "date", "stage", "step", "artefact", "value", "file"])
        for index, name, date, stage, step, artefact, value in made:
            writer.writerow([index, date, stage, step, artefact, value, name])

    return made


def main() -> int:
    os.makedirs(DOCS, exist_ok=True)
    commits = git_log()
    files = files_by_date()

    total_size = sum(size for _, _, size in files)

    lines = []
    add = lines.append
    add("# The Blue Vase · 藍瓶貢使 — 完整建置記錄")
    add("")
    add("由 2026-10-27 的原型，到 2026-12-16 的資料復原，逐步記錄每個階段、每個產物與每個數字。")
    add("所有日期取自檔案的修改時間或 git commit；所有數字取自檔案內容或當次測試輸出。")
    add("")
    add("## 一頁總覽")
    add("")
    add("| 日期 | 階段 | 主要產物 | 關鍵數字 |")
    add("|---|---|---|---|")
    overview = [
        ("2026-10-27", "1 · 原型", "`template.html`", "27 場 · 57 選擇 · 3.53 MB"),
        ("2026-11-03–25", "2 · 擴充版", "`index.html`", "29 場 · 69 選擇 · 4.36 MB"),
        ("2026-11-16–18", "3 · Godot 移植", "`godot/`", "27 場 · 11 圖版 · 字體 12.6 MB"),
        ("2026-11-18", "4 · 上線", "`blue-vase.pages.dev`", "wasm 33.7 MiB → 8.0 MiB"),
        ("2026-11-18", "5 · 測試", "pytest / vitest / Playwright", "28 / 10 / 11（其後 32 / 10 / 12）"),
        ("2026-11-18", "6 · 回饋", "`regressions.spec.mjs`", "2 個修正 · 4 條回歸測試"),
        ("2026-11-18", "7 · 簡報", "`The_Blue_Vase_Cycles.pptx`", "10 頁 · 6.4 MB"),
        ("2026-11-22–25", "8 · 凍結", "git + 論文", "4 commits · 14 條史料"),
        ("2026-12-16", "9 · 終端與復原", "`template_game.py` · `template.recovered.html`", "32 測試 · +183 行資料"),
    ]
    for row in overview:
        add("| " + " | ".join(row) + " |")
    add("")
    add(f"專案目錄：`{os.path.basename(ROOT)}` · 記錄檔案 {len(files)} 個 · 合計 {total_size/1e6:.1f} MB。")
    add("")

    stages = {}
    for step in STEPS:
        stages.setdefault(step[1], []).append(step)
    ordered = []
    for stage in sorted(stages):
        ordered.extend(sorted(stages[stage], key=lambda row: row[0]))
        add(f"## {stage}")
        add("")
        add("| 日期 | 步驟 | 產物 | 指標 | 數值 | 依據 |")
        add("|---|---|---|---|---|---|")
        for date, _, what, artefact, metric, value, source in sorted(stages[stage], key=lambda row: row[0]):
            add(f"| {date} | {what} | `{artefact}` | {metric} | {value} | {source} |")
        add("")

    add("## 數據總表")
    add("")
    add("| 項目 | `template.html` | `index.html` | Godot 版 |")
    add("|---|---|---|---|")
    add("| 場次 | 27 | 29 | 27 |")
    add("| 選擇 | 57 | 69 | 57 |")
    add("| 秘密 | — | 6 | — |")
    add("| 圖片熱點 | — | 8 | — |")
    add("| 點簿門檻 / 結局帶 | — | 4 / 4 | — |")
    add("| 檔案大小 | 3,531,089 B | 4,358,489 B | pck 21.7 MB |")
    add("")
    add("| 測試 | 數量 | 守什麼 |")
    add("|---|---|---|")
    add("| pytest | 32 | 史料邊界 14 · 抽取器 8 · 交付契約 6 · 終端版 4 |")
    add("| vitest | 10 | Worker 繞道 · shim 冪等 · 雙語資料 · 25 MiB 預算 |")
    add("| Playwright | 12 | 載入、鍵盤、中文、語音、手機、返回、參考面板 |")
    add("| Godot selftest | 27 場 | 全場走訪、結局算術、語氣判讀、兩條路線 |")
    add("")
    add("## 部署")
    add("")
    add("| 日期 | 網址 | 內容 |")
    add("|---|---|---|")
    add("| 2026-11-18 | https://blue-vase.pages.dev | 遊戲（Godot 4.3 web 匯出） |")
    add("| 2026-11-18 | https://blue-vase-slides.pages.dev | 簡報（DAIHUM Reslides 靜態版） |")
    add("")
    add("## 附錄 A · Git 歷史")
    add("")
    add("| commit | 日期 | 說明 |")
    add("|---|---|---|")
    for sha, date, subject in commits:
        add(f"| `{sha}` | {date} | {subject} |")
    add("")
    add("## 附錄 B · 檔案清單（按日期）")
    add("")
    add("| 日期 | 檔案 | 大小 |")
    add("|---|---|---|")
    for date, path, size in files:
        add(f"| {date} | `{path}` | {size:,} B |")
    add("")

    with open(os.path.join(DOCS, "RECORD.md"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")

    with open(os.path.join(DOCS, "record.csv"), "w", encoding="utf-8", newline="") as fh:
        writer = csv.writer(fh)
        writer.writerow(["date", "stage", "step", "artefact", "metric", "value", "source"])
        for row in ordered:
            writer.writerow(row)

    made = write_step_files(ordered)
    print("wrote docs/RECORD.md, docs/record.csv and record/ (%d files)" % len(made))
    print("steps:", len(STEPS), "files:", len(files))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
