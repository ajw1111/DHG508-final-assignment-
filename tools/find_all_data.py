#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Find every piece of data about the game, wherever it lives.

    python3 tools/find_all_data.py

Writes:
    docs/DATA-INVENTORY.md   what data exists, in which file, how much of it
    docs/data-inventory.csv  the same rows for a spreadsheet

The scan covers the working tree, the git history (older builds of index.html),
the Godot data files, the recovered material, the research registers and the
media (plates, portrait, fonts, screenshots).
"""

from __future__ import annotations

import csv
import datetime
import json
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
DOCS = os.path.join(ROOT, "docs")
sys.path.insert(0, HERE)

import extract_godot_data as webgame  # noqa: E402

TABLES_IN_INDEX = ["HOTSPOTS", "SECRETS", "LEDGER_THRESHOLDS", "ENDING_BANDS",
                   "STATS", "TONE_WORDS", "LOCAL_LINES"]
TABLES_IN_TEMPLATE = ["KW", "REACT", "RROAD", "SPEAK", "SIMVOICE", "HEAR",
                      "PANELKEY", "REFS", "REFLINKS", "EVENTS", "BONUS_POOLS"]


def when(path):
    return datetime.datetime.fromtimestamp(os.path.getmtime(path)).strftime("%Y-%m-%d")


def size(path):
    try:
        return os.path.getsize(path)
    except OSError:
        return 0


def read(path):
    return open(path, encoding="utf-8", errors="replace").read()


def grab(src, name):
    try:
        return webgame.grab_literal(src, name)
    except Exception:
        return None


def html_stats(path):
    src = read(path)
    nodes = grab(src, "NODES") or {}
    choices = sum(len(v.get("choices") or []) for v in nodes.values() if isinstance(v, dict))
    tables = {}
    for name in TABLES_IN_TEMPLATE + TABLES_IN_INDEX:
        value = grab(src, name)
        if value is not None:
            tables[name] = len(value) if hasattr(value, "__len__") else 1
    plates = len(re.findall(r'data:image/', src))
    return {"scenes": len(nodes), "choices": choices, "tables": tables, "plates": plates}


def git_blobs():
    """Every html/json blob git remembers, with its scene count if it parses."""
    out = []
    try:
        listing = subprocess.check_output(
            ["git", "-C", ROOT, "rev-list", "--all", "--objects"], text=True)
    except Exception:
        return out
    for line in listing.splitlines():
        parts = line.split(" ", 1)
        if len(parts) != 2:
            continue
        sha, path = parts
        out.append((sha, path))
    return out


def main() -> int:
    os.makedirs(DOCS, exist_ok=True)
    rows = []          # (area, path, kind, detail, bytes, date)

    def add(area, path, kind, detail, size_bytes=None, date=None):
        rel = os.path.relpath(path, ROOT) if os.path.isabs(path) else path
        rows.append((area, rel, kind, detail,
                     size(os.path.join(ROOT, rel)) if size_bytes is None else size_bytes,
                     date or (when(os.path.join(ROOT, rel)) if os.path.exists(os.path.join(ROOT, rel)) else "")))

    # ---------------------------------------------------------- story files
    story = {}
    for name in ("template.html", "index.html", "template.recovered.html"):
        path = os.path.join(ROOT, name)
        if not os.path.exists(path):
            continue
        stats = html_stats(path)
        story[name] = stats
        table_text = ", ".join(f"{k} {v}" for k, v in stats["tables"].items())
        add("story", name, "HTML build",
            f"{stats['scenes']} scenes · {stats['choices']} choices · {table_text} · {stats['plates']} inline images",
            size(path), when(path))

    # ------------------------------------------------------------ godot data
    data_dir = os.path.join(ROOT, "godot", "data")
    nodes_path = os.path.join(data_dir, "nodes.json")
    if os.path.exists(nodes_path):
        nodes = json.load(open(nodes_path, encoding="utf-8"))
        choices = sum(len(n.get("choices") or []) for n in nodes.values())
        add("godot", "godot/data/nodes.json", "JSON story",
            f"{len(nodes)} scenes · {choices} choices", size(nodes_path), when(nodes_path))
    meta_path = os.path.join(data_dir, "meta.json")
    if os.path.exists(meta_path):
        meta = json.load(open(meta_path, encoding="utf-8"))
        add("godot", "godot/data/meta.json", "JSON meta",
            f"gifts {len(meta.get('gifts', []))} · refs {len(meta.get('refs', {}).get('en', []))} · "
            f"plates {len(meta.get('plates', {}))} · voices {len(meta.get('voices', {}))}",
            size(meta_path), when(meta_path))
    map_path = os.path.join(data_dir, "map.json")
    if os.path.exists(map_path):
        route_map = json.load(open(map_path, encoding="utf-8"))
        add("godot", "godot/data/map.json", "JSON map",
            f"{len(route_map.get('routes', {}))} roads · {len(route_map.get('dots', []))} cities · "
            f"{len(route_map.get('labels', []))} labels", size(map_path), when(map_path))

    # -------------------------------------------------------------- recovered
    lost = os.path.join(ROOT, "recovered", "lost-data.json")
    if os.path.exists(lost):
        payload = json.load(open(lost, encoding="utf-8"))
        add("recovered", "recovered/lost-data.json", "JSON",
            f"tables {len(payload.get('tables', {}))} · scenes {len(payload.get('scenes', {}))} · "
            f"revised {len(payload.get('revised', {}))}", size(lost), when(lost))

    # --------------------------------------------------------------- research
    claims_path = os.path.join(ROOT, "research", "claims.json")
    if os.path.exists(claims_path):
        claims = json.load(open(claims_path, encoding="utf-8")).get("claims", [])
        grades = {}
        for c in claims:
            grades[c.get("grade", "?")] = grades.get(c.get("grade", "?"), 0) + 1
        add("research", "research/claims.json", "JSON claims",
            f"{len(claims)} claims (" + ", ".join(f"{k} {v}" for k, v in grades.items()) + ")",
            size(claims_path), when(claims_path))
    evidence = os.path.join(ROOT, "paper", "evidence.csv")
    if os.path.exists(evidence):
        n = len(list(csv.DictReader(open(evidence, encoding="utf-8"))))
        add("research", "paper/evidence.csv", "CSV evidence", f"{n} rows", size(evidence), when(evidence))

    # ----------------------------------------------------------------- server
    server = os.path.join(ROOT, "server.js")
    if os.path.exists(server):
        src = read(server)
        m = re.search(r"const SCENES\s*=\s*\{(.*?)\n\};", src, re.S)
        n = len(re.findall(r"^\s{2}[A-Za-z]+:", m.group(1), re.M)) if m else 0
        add("server", "server.js", "JS scene blurbs", f"{n} scene descriptions for the chat proxy",
            size(server), when(server))

    # ------------------------------------------------------------------ media
    for pattern, folder in [
        (r"\.(jpg|jpeg|png|svg)$", "godot/assets/plates"),
        (r"\.(ttf|otf)$", "godot/assets/fonts"),
        (r"\.(png|jpg)$", "slides-assets"),
        (r"\.(png|jpg)$", "public/img"),
        (r"\.(pptx|pdf|html)$", "artifacts/presentations"),
    ]:
        directory = os.path.join(ROOT, folder)
        if not os.path.isdir(directory):
            continue
        files = [f for f in sorted(os.listdir(directory)) if re.search(pattern, f, re.I)]
        total = sum(size(os.path.join(directory, f)) for f in files)
        add("media", folder, "files", f"{len(files)} files · {total:,} B total",
            size_bytes=total, date=when(directory))

    # ------------------------------------------------------------ git history
    blobs = []
    for sha, path in git_blobs():
        if not path.endswith((".html", ".json")):
            continue
        try:
            body = subprocess.check_output(["git", "-C", ROOT, "cat-file", "-p", sha], text=True)
        except Exception:
            continue
        if path.endswith(".html"):
            if "NODES" not in body:
                continue
            nodes = grab(body, "NODES") or {}
            if not nodes:
                continue
            choices = sum(len(v.get("choices") or []) for v in nodes.values() if isinstance(v, dict))
            detail = f"historical blob {sha[:8]} · {len(nodes)} scenes · {choices} choices"
        else:
            if '"scenes"' not in body and '"choices"' not in body:
                continue
            try:
                payload = json.loads(body)
            except Exception:
                continue
            if isinstance(payload, dict) and "choices" in json.dumps(payload)[:4000]:
                detail = f"historical blob {sha[:8]} · {len(payload)} scenes"
            else:
                continue
        blobs.append((sha, path, detail))

    for sha, path, detail in sorted(set(blobs)):
        add("git", path, "git blob", detail, size_bytes=0, date="")

    # ----------------------------------------------------------------- report
    md = []
    md.append("# The Blue Vase · Data Inventory ／ 資料清單")
    md.append("")
    md.append("Every store of game data found on this machine: the two HTML builds, the Godot data, "
              "the recovered material, the research registers, the media, and the older builds that "
              "survive only in git.")
    md.append("")
    md.append("本機上所有遊戲資料的出處：兩個 HTML 版本、Godot 資料、復原材料、研究登記冊、媒體，"
              "以及只存在於 git 的舊版本。")
    md.append("")

    md.append("## 1 · Story data ／ 故事資料")
    md.append("")
    md.append("| File 檔案 | Date 日期 | Scenes 場 | Choices 選項 | Tables 資料表 | Images 圖 | Size 大小 |")
    md.append("|---|---|---|---|---|---|---|")
    for name, stats in story.items():
        tables = ", ".join(f"{k} {v}" for k, v in sorted(stats["tables"].items()))
        md.append(f"| `{name}` | {when(os.path.join(ROOT, name))} | {stats['scenes']} | {stats['choices']} | "
                  f"{tables} | {stats['plates']} | {size(os.path.join(ROOT, name)):,} B |")
    md.append("")
    md.append("`template.html` carries the tone tables (`KW`, `REACT`, `RROAD`); `index.html` carries the "
              "seven later tables and two extra scenes; `template.recovered.html` is the prototype with "
              "those seven tables and both scenes put back.")
    md.append("")

    md.append("## 2 · Everything else ／ 其餘資料")
    md.append("")
    md.append("| Area 範圍 | Path 路徑 | What it holds 內容 | Size 大小 | Date 日期 |")
    md.append("|---|---|---|---|---|")
    seen = set()
    for area, path, kind, detail, bytes_, date in rows:
        if area == "story" or (area, path, detail) in seen:
            continue
        seen.add((area, path, detail))
        md.append(f"| {area} | `{path}` | {detail} | {bytes_:,} B | {date} |")
    md.append("")

    md.append("## 3 · Catalogues written from this data ／ 由這些資料整理的目錄")
    md.append("")
    md.append("| File 檔案 | What it is 內容 | Size 大小 |")
    md.append("|---|---|---|")
    for name, what in [
        ("DATA-LEDGER.md", "every data item of both builds, English then Chinese"),
        ("docs/DATA-LEDGER.md", "the same file, kept in docs/"),
        ("docs/data-ledger.csv", "the same items as rows"),
        ("docs/RECORD.md", "the build record, stage by stage, with dates"),
        ("record/", "one dated file per build step"),
        ("paper/evidence.csv", "the 14 historical claims and their locators"),
        ("recovered/", "the data template.html lacked, exported on its own"),
    ]:
        target = os.path.join(ROOT, name)
        if os.path.isdir(target):
            files = [f for f in os.listdir(target) if not f.startswith(".")]
            md.append(f"| `{name}` | {what} | {len(files)} files |")
        else:
            md.append(f"| `{name}` | {what} | {size(target):,} B |")
    md.append("")

    md.append("## 4 · Consistency ／ 一致性")
    md.append("")
    t = story.get("template.html", {})
    i = story.get("index.html", {})
    r = story.get("template.recovered.html", {})
    md.append("| Check 檢查 | Result 結果 |")
    md.append("|---|---|")
    md.append(f"| template.html scenes / choices | {t.get('scenes')} / {t.get('choices')} |")
    md.append(f"| index.html scenes / choices | {i.get('scenes')} / {i.get('choices')} |")
    md.append(f"| template.recovered.html scenes | {r.get('scenes')} |")
    godot_scenes = "-"
    if os.path.exists(nodes_path):
        godot_scenes = len(json.load(open(nodes_path, encoding="utf-8")))
    md.append(f"| godot/data/nodes.json scenes | {godot_scenes} |")
    md.append(f"| template = godot (27 scenes) | {'yes' if t.get('scenes') == godot_scenes else 'no'} |")
    md.append(f"| index − template | { (i.get('scenes') or 0) - (t.get('scenes') or 0) } scenes |")
    md.append("")

    md.append("## 5 · Where each piece lives only once ／ 只出現一次的重要資料")
    md.append("")
    md.append("| Data 資料 | Only in 只存在於 | Risk 風險 |")
    md.append("|---|---|---|")
    md.append("| Two scenes `countinghouse`, `macartneyQuay` | `index.html` (and `template.recovered.html`, `recovered/lost-data.json`) | "
              "reads fine; the Godot build has them only if you re-extract |")
    md.append("| Seven tables (hotspots, secrets, ledger, bands, stats, tone words, local lines) | `index.html` + `template.recovered.html` | not in the Godot build by design |")
    md.append("| Tone tables `KW`, `REACT`, `RROAD`, `SPEAK`, `SIMVOICE`, `HEAR`, `PANELKEY`, `REFS`, `REFLINKS` | `template.html` | the Godot build copies them into `lines.gd` / `meta.json` |")
    md.append("| The 職貢圖 portrait | `index.html` only (the prototype has a `{{PORTRAIT}}` slot) | `godot/assets/plates/portrait.jpg` is the copy to keep |")
    md.append("| 11 plates | both HTML builds and `godot/assets/plates` | safe, three copies |")
    md.append("| Chat-proxy scene blurbs | `server.js` | not used by the deployed web build |")
    md.append("")

    md.append("## 6 · Older builds kept by git ／ git 內的舊版本")
    md.append("")
    md.append("| Blob | Path | Contents |")
    md.append("|---|---|---|")
    for sha, path, detail in sorted(set(blobs)):
        md.append(f"| `{sha[:8]}` | `{path}` | {detail} |")
    md.append("")
    md.append("`git show <blob>` prints any of them; nothing has been deleted from history.")
    md.append("")

    text = "\n".join(md) + "\n"
    with open(os.path.join(DOCS, "DATA-INVENTORY.md"), "w", encoding="utf-8") as fh:
        fh.write(text)
    with open(os.path.join(DOCS, "data-inventory.csv"), "w", encoding="utf-8", newline="") as fh:
        writer = csv.writer(fh)
        writer.writerow(["area", "path", "kind", "detail", "bytes", "date"])
        for row in rows:
            writer.writerow(row)

    print("wrote docs/DATA-INVENTORY.md and docs/data-inventory.csv")
    print("story files:", ", ".join(story))
    print("rows:", len(rows), "| git blobs:", len(set(blobs)))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
