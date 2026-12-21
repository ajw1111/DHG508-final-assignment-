#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""One data ledger for both builds — `template.html` and `index.html`.

The prototype (`template.html`, build 42, 2026-10-27) and the later build
(`index.html`, 2026-11-03, finalised 2026-11-25) share most of their data. This
script takes the union, prefers the later text where they differ, and prints
every item in English first and Chinese second.

    python3 tools/make_data_ledger.py

Writes:
    DATA-LEDGER.md              (repository root)
    docs/DATA-LEDGER.md
    docs/data-ledger.csv
    docs/data-ledger.html
"""

from __future__ import annotations

import csv
import datetime
import html as html_mod
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)
sys.path.insert(0, ROOT)

import extract_godot_data as webgame  # noqa: E402
import template_game as terminal  # noqa: E402

TEMPLATE = os.path.join(ROOT, "template.html")
INDEX = os.path.join(ROOT, "index.html")
DOCS = os.path.join(ROOT, "docs")

D_TEMPLATE = "2026-10-27"
D_INDEX = "2026-11-03"
D_INDEX_FINAL = "2026-11-25"


def load_nodes(path):
    src = open(path, encoding="utf-8").read()
    raw = webgame.grab_literal(src, "NODES")
    out = {}
    for key, value in raw.items():
        cleaned = webgame.clean_node(value)
        if cleaned:
            out[key] = cleaned
    return out


def fmt_diff(diff):
    if not diff:
        return ""
    bits = []
    for key in ("silver", "face", "favor", "health", "day"):
        if diff.get(key):
            bits.append(f"{key} {int(diff[key]):+d}")
    return ", ".join(bits)


def fmt_ops(ops, indent=0):
    out = []
    for op in ops or []:
        kind = op.get("op")
        pad = "  " * indent
        if kind == "log":
            out.append(f'{pad}log — {op.get("en", "")}')
        elif kind == "addF":
            out.append(f'{pad}add — {fmt_diff(op.get("d"))}')
        elif kind == "set":
            out.append(f'{pad}set {op.get("field")} = {op.get("value")}')
        elif kind == "add":
            out.append(f'{pad}{op.get("field")} += {op.get("value")}')
        elif kind == "gift":
            out.append(f'{pad}gift({op.get("id")}).{op.get("field")} = {op.get("value")}')
        elif kind == "echo":
            out.append(f"{pad}echo — carry the sentence into the next scene")
        elif kind == "if":
            for branch in op.get("branches", []):
                cond = branch.get("cond")
                label = "else" if cond is None else json.dumps(cond, ensure_ascii=False)
                out.append(f"{pad}if {label}:")
                out.extend(fmt_ops(branch.get("ops", []), indent + 1))
        elif kind in ("coin", "click", "gong"):
            out.append(f"{pad}{kind}()")
        elif kind == "raw":
            out.append(f'{pad}raw — {op.get("js", "")}')
    return out


def next_label(choice, node):
    if "nextFn" in choice:
        spec = choice["nextFn"]
        if spec.get("kind") == "route":
            return f'route → sea:{spec.get("sea")} · canal:{spec.get("canal")} · mule:{spec.get("mule")}'
        if spec.get("kind") == "node":
            return spec.get("id", "")
        return f'expr: {spec.get("expr", "")}'
    if "next" in choice:
        return str(choice["next"])
    return f'askNext: {node.get("askNext", "")}'


def story_order(nodes):
    order, queue = [], ["intro"]
    while queue:
        node_id = queue.pop(0)
        if node_id in order or node_id not in nodes:
            continue
        order.append(node_id)
        node = nodes[node_id]
        for choice in node.get("choices", []):
            targets = []
            if "nextFn" in choice:
                spec = choice["nextFn"]
                if spec.get("kind") == "route":
                    targets = [spec.get("sea", ""), spec.get("canal", ""), spec.get("mule", "")]
                elif spec.get("kind") == "node":
                    targets = [spec.get("id", "")]
                elif "ending._next" in str(spec.get("expr", "")):
                    targets = ["endA", "endB", "endC", "endD"]
                elif "state.route" in str(spec.get("expr", "")):
                    targets = ["castoffSea", "castoffCanal", "castoffMule"]
            else:
                targets = [str(choice.get("next", ""))]
            for target in targets:
                if target and target not in order:
                    queue.append(target)
        if node.get("askNext"):
            queue.append(str(node["askNext"]))
    for node_id in nodes:
        if node_id not in order:
            order.append(node_id)
    return order


def same_scene(a, b):
    if a is None or b is None:
        return False
    if a.get("text") != b.get("text") or a.get("textZh") != b.get("textZh"):
        return False
    if len(a.get("choices") or []) != len(b.get("choices") or []):
        return False
    keys_a, keys_b = set(a), set(b)
    return keys_a == keys_b


def main() -> int:
    os.makedirs(DOCS, exist_ok=True)
    template_nodes = load_nodes(TEMPLATE)
    index_nodes = load_nodes(INDEX)

    merged = dict(template_nodes)
    merged.update(index_nodes)          # the later build wins
    order = story_order(merged)

    index_src = open(INDEX, encoding="utf-8").read()
    template_src = open(TEMPLATE, encoding="utf-8").read()

    def grab(src, name, default=None):
        try:
            return webgame.grab_literal(src, name)
        except Exception:
            return default

    rows = []
    md = []
    add = rows.append

    md.append("# The Blue Vase · Data Ledger ／ 《藍瓶貢使》資料總帳")
    md.append("")
    md.append("**Two builds, one ledger.** Everything in `template.html` (build 42, 2026-10-27) "
              "and `index.html` (2026-11-03, finalised 2026-11-25), listed item by item. "
              "English first, Chinese after.")
    md.append("")
    md.append("**兩個版本，一本總帳。** `template.html`（build 42，2026-10-27）與 "
              "`index.html`（2026-11-03，2026-11-25 定稿）的全部資料，逐項列出；英文在前，中文在後。")
    md.append("")
    md.append("Generated by `python3 tools/make_data_ledger.py` from the two HTML files. "
              "表格版：`docs/data-ledger.csv`；網頁版：`docs/data-ledger.html`。")
    md.append("")

    # ------------------------------------------------------------ contents
    md.append("## Contents ／ 目錄")
    md.append("")
    md.append("| # | English | 中文 | Date 日期 |")
    md.append("|---|---|---|---|")
    contents = [
        ("0", "Timeline", "時間線", "2026-10-27 → 11-25"),
        ("1", "Constants", "常數與初始值", D_TEMPLATE),
        ("2", "Gifts", "禮物", D_TEMPLATE),
        ("3", "Scenes", "場景（29）", "10-27 / 11-03"),
        ("4", "Road events", "路上事件", D_TEMPLATE),
        ("5", "Answering in your own words", "自由作答", "10-27 / 11-03"),
        ("6", "Voices and panels", "聲音與面板", "10-27 / 11-03"),
        ("7", "References", "參考資料", D_TEMPLATE),
        ("8", "Map", "地圖", D_TEMPLATE),
        ("9", "Only in index.html", "只見於 index.html", "11-03 · 11-25"),
        ("10", "Revised scenes", "修訂場次", "11-03 · 11-25"),
    ]
    for row in contents:
        md.append("| " + " | ".join(row) + " |")
    md.append("")

    # ------------------------------------------------------------ timeline
    md.append("## 0 · Timeline ／ 時間線")
    md.append("")
    md.append("| Date 日期 | File 檔案 | Change 變動 | Data 資料 |")
    md.append("|---|---|---|---|")
    md.append(f"| **{D_TEMPLATE} 05:57** | `template.html` | First complete build (build 42). "
              "27 scenes · 57 choices · 4 counters · 6 gifts · 6 road events · 11 panels | "
              "首個完整版本：27 場、57 個選項、4 項數值、6 件禮物、6 個路上事件、11 個面板 |")
    md.append(f"| {D_INDEX} | `index.html` | Two scenes, seven choices and seven tables added; six scenes revised | "
              "新增 2 場、7 個選項、7 張資料表；修訂 6 場 |")
    md.append(f"| {D_INDEX_FINAL} | `index.html` | Final text and layout | 文字與版面定稿：29 場、69 個選項 |")
    md.append("")

    # ------------------------------------------------------------ constants
    md.append(f"## 1 · Constants ／ 常數（{D_TEMPLATE}）")
    md.append("")
    md.append("| Key 名稱 | Value 值 | English | 中文 |")
    md.append("|---|---|---|---|")
    constants = [
        ("silver", "500", "Silver in taels, 0–20000; the bar is full at 1200", "紋銀，0–20000；進度條以 1200 為滿"),
        ("face", "50", "Face, 0–100", "面子，0–100"),
        ("favor", "10", "Imperial favour, 0–100", "聖眷，0–100"),
        ("health", "100", "Health, 0–100; at 0 the journey ends at `dead`", "體力，0–100；到 0 即入 dead 結局"),
        ("day", "1", "The game opens on Day 1", "由第 1 日開始"),
        ("DEADLINE", "52", "The audience must happen before Day 52", "第 52 日前須抵熱河覲見"),
        ("silverAboard", "1", "Share of silver carried aboard (1 / 0.5 / 0)", "上船銀兩比例（1／0.5／0）"),
        ("provisions", "0", "Provisions 0–2; wounds scaled by 1 / 0.75 / 0.5", "糧秣 0–2；受傷乘 1／0.75／0.5"),
        ("muskets", "false", "Six muskets: they stop the bandits on the land roads", "六桿火槍：陸路遇盜時震懾"),
        ("spares", "false", "Spare canvas: it softens the storm at sea", "備帆：海路風浪減傷"),
        ("route", "null", "Which road north: sea / canal / mule", "北上路線：sea／canal／mule"),
        ("centrepiece", "null", "The gift carried to the throne: vase / telescope / porcelain / airpump",
         "御前主件：vase／telescope／porcelain／airpump"),
        ("kowtow", "null", "How far you kneel: full / knee / compromise", "叩頭方式：full／knee／compromise"),
        ("coached", "false", "Whether Poirot drilled you in court ceremony", "有否受蒲若神父禮儀訓練"),
    ]
    for key, value, en, zh in constants:
        md.append(f"| `{key}` | `{value}` | {en} | {zh} |")
        add((D_TEMPLATE, "constant", key, en, zh, value))
    md.append("")

    # ---------------------------------------------------------------- gifts
    md.append(f"## 2 · Gifts ／ 禮物（{D_TEMPLATE}）")
    md.append("")
    md.append("| # | id | English | 中文 | Start 初始 |")
    md.append("|---|---|---|---|---|")
    for i, gift in enumerate(terminal.GIFTS, 1):
        md.append(f"| {i} | `{gift['id']}` | {gift['n']} | {gift['nZh']} | unused 未送出 |")
        add((D_TEMPLATE, "gift", gift["id"], gift["n"], gift["nZh"], "initial"))
    md.append("")

    # --------------------------------------------------------------- scenes
    md.append("## 3 · Scenes ／ 場景")
    md.append("")
    md.append("The order below follows the story, from the prologue. Each scene gives its source, "
              "its flags, the full text in both languages, and every choice.")
    md.append("")
    md.append("以下按遊戲流程排列；每場標明出處、旗標、中英全文與每個選項。")
    md.append("")
    total_choices = 0
    for number, node_id in enumerate(order, 1):
        node = merged[node_id]
        en_title = node.get("t", "")
        zh_title = node.get("zh", "")
        if node_id in template_nodes and same_scene(template_nodes[node_id], index_nodes.get(node_id)):
            source = f"template.html · {D_TEMPLATE}"
        elif node_id in template_nodes:
            source = f"index.html · revised {D_INDEX} / {D_INDEX_FINAL}"
        else:
            source = f"index.html · {D_INDEX}"
        md.append(f"### 3.{number} `{node_id}` — {en_title} ／ {zh_title}")
        md.append("")
        md.append(f"Source 出處：{source}")
        md.append("")
        add((D_INDEX if "index" in source else D_TEMPLATE, "scene", node_id, en_title, zh_title, source))
        flags = []
        if node.get("panel"):
            flags.append(f"panel `{node['panel']}`")
        if node.get("map"):
            flags.append(f"map `{node['map']}`")
        if node.get("ask"):
            flags.append(f"free answer → `{node.get('askNext', '')}`")
        for flag in ("road", "tent", "yamen", "market", "gong", "ship"):
            if node.get(flag):
                flags.append(f"`{flag}`")
        if node.get("onEnter"):
            flags.append("onEnter")
        if flags:
            md.append("Flags 旗標：" + " · ".join(flags))
            md.append("")
        if node.get("onEnter"):
            lines = fmt_ops(node["onEnter"])
            if lines:
                md.append("Entry effects 進場效果：")
                md.append("")
                md.append("```")
                md.extend(lines)
                md.append("```")
                md.append("")
        md.append("**English**")
        md.append("")
        md.append((node.get("text") or "").strip())
        md.append("")
        md.append("**中文**")
        md.append("")
        md.append((node.get("textZh") or "").strip())
        md.append("")
        if node.get("histNote") or node.get("histZh"):
            md.append("Historical note 史註：")
            md.append("")
            if node.get("histNote"):
                md.append(node["histNote"].strip())
                md.append("")
            if node.get("histZh"):
                md.append(node["histZh"].strip())
                md.append("")
        if node.get("say"):
            md.append("Spoken opening 開口說（voice `%s`）：" % node.get("voice", ""))
            for line in node["say"]:
                md.append(f"- {line}")
            md.append("")
        if node.get("sim"):
            md.append("Scripted exchange 對白：")
            md.append("")
            for turn in node["sim"]:
                role = turn.get("role", "")
                md.append(f"- `{role}` — {turn.get('say', '')}")
                if turn.get("en") and turn.get("en") != turn.get("say"):
                    md.append(f"  - English: {turn['en']}")
                if turn.get("zh") and turn.get("zh") != turn.get("say"):
                    md.append(f"  - 中文: {turn['zh']}")
                if turn.get("gloss"):
                    md.append(f"  - gloss: {turn['gloss']}")
            md.append("")
        choices = node.get("choices") or []
        total_choices += len(choices)
        if choices:
            md.append("| # | English | 中文 | Hint 提示 | Cost 代價 | Effect 效果 | Next 下一場 |")
            md.append("|---|---|---|---|---|---|---|")
            for i, choice in enumerate(choices, 1):
                cost = f"{int(choice['cost'])} taels" if choice.get("cost") else ""
                hint = str(choice.get("hint") or choice.get("hintZh") or "").replace("|", "\\|")
                md.append("| %d | %s | %s | %s | %s | %s | `%s` |" % (
                    i,
                    str(choice.get("label", "")).replace("|", "\\|"),
                    str(choice.get("labelZh", "")).replace("|", "\\|"),
                    hint, cost, fmt_diff(choice.get("diff")), next_label(choice, node)))
                add((D_INDEX if "index" in source else D_TEMPLATE, "choice", f"{node_id}#{i}",
                     choice.get("label", ""), choice.get("labelZh", ""),
                     "cost=%s; diff=%s; next=%s" % (cost, fmt_diff(choice.get("diff")), next_label(choice, node))))
            md.append("")
            extra = []
            for i, choice in enumerate(choices, 1):
                if choice.get("harlow"):
                    extra.append(f"- Choice {i} · 選項 {i}: Harlow — {choice['harlow']}")
                for key, label in (("priestEn", "Poirot EN"), ("priestZh", "Poirot 中文"),
                                   ("priestSay", "Poirot pinyin"), ("punEn", "Punqua EN"),
                                   ("punZh", "Punqua 中文"), ("punSay", "Punqua Cantonese")):
                    if choice.get(key):
                        extra.append(f"  - {label}: {choice[key]}")
            if extra:
                md.append("Interpreting 口譯：")
                md.append("")
                md.extend(extra)
                md.append("")
            for i, choice in enumerate(choices, 1):
                lines = fmt_ops(choice.get("act") or [])
                if lines:
                    md.append(f"Actions for choice {i} ／ 選項 {i} 的動作：")
                    md.append("")
                    md.append("```")
                    md.extend(lines)
                    md.append("```")
                    md.append("")

    md.append(f"Scenes 場景：**{len(order)}** · Choices 選項：**{total_choices}**")
    md.append("")

    # --------------------------------------------------------------- events
    md.append(f"## 4 · Road events ／ 路上事件（{D_TEMPLATE}）")
    md.append("")
    md.append("Six events, seven versions: the bandits appear once with muskets and once without.")
    md.append("")
    md.append("六個事件、七個版本：盜匪分有火槍與無火槍兩種。")
    md.append("")
    seen = {}
    routes_for = {}
    for route in ("sea", "canal", "mule"):
        for muskets in (False, True):
            for seed in range(400):
                terminal.Game.journey_nodes.clear()
                game = terminal.Game(merged, seed=seed)
                game.s["route"] = route
                game.s["muskets"] = muskets
                before = set(terminal.Game.journey_nodes)
                game.journey(1)
                for key, ev in terminal.Game.journey_nodes.items():
                    if key not in before:
                        tag = ev["t"] + "|" + ev["zh"] + "|" + str(len(ev["choices"]))
                        seen.setdefault(tag, ev)
                        routes_for.setdefault(tag, set()).add(route)
    for tag, ev in seen.items():
        routes = "／".join(r for r in ("sea", "canal", "mule") if r in routes_for[tag])
        md.append(f"### {ev['t']} ／ {ev['zh']}（{routes}）")
        md.append("")
        md.append("**English**")
        md.append("")
        md.append(ev["text"])
        md.append("")
        md.append("**中文**")
        md.append("")
        md.append(ev["textZh"])
        md.append("")
        md.append("| # | English | 中文 | Cost 代價 | Effect 效果 |")
        md.append("|---|---|---|---|---|")
        for i, c in enumerate(ev["choices"], 1):
            cost = f"{int(c['cost'])} taels" if c.get("cost") else ""
            md.append("| %d | %s | %s | %s | %s |" % (i, c.get("label", ""), c.get("labelZh", ""), cost, fmt_diff(c.get("diff"))))
        md.append("")

    # ------------------------------------------------------------- tone data
    kw = grab(template_src, "KW")
    react = grab(template_src, "REACT")
    rroad = grab(template_src, "RROAD")
    tone_words = grab(index_src, "TONE_WORDS")

    md.append("## 5 · Answering in your own words ／ 自由作答")
    md.append("")
    md.append("### 5.1 Keywords ／ 關鍵詞")
    md.append("")
    md.append(f"`template.html` · {D_TEMPLATE}")
    md.append("")
    for tone, words in (kw or {}).items():
        md.append(f"- **{tone}** ({len(words)}) — " + "、".join(words))
    md.append("")
    if tone_words:
        md.append(f"`index.html` adds a second list, `TONE_WORDS` · {D_INDEX}：")
        md.append("")
        for tone, words in tone_words.items():
            md.append(f"- **{tone}** ({len(words)}) — " + "、".join(words))
        md.append("")
    md.append("### 5.2 Reactions ／ 反應")
    md.append("")
    md.append("| Tone 語氣 | English | 中文 | Effect 效果 |")
    md.append("|---|---|---|---|")
    for tone, r in (react or {}).items():
        md.append("| %s | %s | %s | %s |" % (tone, r.get("en", ""), r.get("zh", ""), fmt_diff(r.get("diff"))))
    md.append("")
    md.append("### 5.3 On the road ／ 路上作答")
    md.append("")
    for tone, r in (rroad or {}).items():
        md.append(f"- **{tone}** — {r.get('en', '')} ／ {r.get('zh', '')}")
    md.append("")

    # ---------------------------------------------------------- voices/panels
    speak = grab(template_src, "SPEAK")
    simvoice = grab(template_src, "SIMVOICE")
    hear = grab(template_src, "HEAR")
    panel_key = grab(template_src, "PANELKEY")

    md.append("## 6 · Voices and panels ／ 聲音與面板")
    md.append("")
    md.append("### 6.1 `SPEAK`")
    md.append("")
    for voice, cue in (speak or {}).items():
        md.append(f"- **{voice}** — prefs `{cue.get('prefs')}`")
        for line in cue.get("lines", []):
            md.append(f"  - {line}")
    md.append("")
    md.append("### 6.2 `SIMVOICE`")
    md.append("")
    md.append("| Role 角色 | English | 中文 | rate | pitch |")
    md.append("|---|---|---|---|---|")
    for role, v in (simvoice or {}).items():
        md.append("| %s | %s | %s | %s | %s |" % (role, v.get("who", ""), v.get("whoZh", ""), v.get("rate", ""), v.get("pitch", "")))
    md.append("")
    md.append("### 6.3 `HEAR` — who hears you ／ 誰在聽")
    md.append("")
    for node_id, h in (hear or {}).items():
        md.append(f"- `{node_id}` — {h.get('who', '')} ／ {h.get('whoZh', '')}" + (f" · voice `{h['voice']}`" if h.get("voice") else ""))
    md.append("")
    md.append("### 6.4 Panels ／ 面板")
    md.append("")
    for dom, key in (panel_key or {}).items():
        md.append(f"- `{dom}` → `{key}`")
    md.append("")

    # --------------------------------------------------------------- refs
    refs = grab(template_src, "REFS")
    reflinks = grab(template_src, "REFLINKS")
    md.append(f"## 7 · References ／ 參考資料（{D_TEMPLATE}）")
    md.append("")
    for lang in ("en", "zh"):
        md.append(f"### `REFS.{lang}`")
        md.append("")
        for r in (refs or {}).get(lang, []):
            md.append(f"- **{r.get('t', '')}** (`{r.get('k', '')}`) — {r.get('b', '')}")
            md.append(f"  - cite: {r.get('cite', '')}")
        md.append("")
    md.append("### Inline links ／ 內嵌連結詞")
    md.append("")
    for lang in ("en", "zh"):
        for entry in (reflinks or {}).get(lang, []):
            md.append(f"- {lang} `{entry.get('k')}` — " + "、".join(entry.get("terms", [])))
    md.append("")

    # ---------------------------------------------------------------- map
    md.append(f"## 8 · Map ／ 地圖（{D_TEMPLATE}）")
    md.append("")
    md.append("- Three roads north 三條路線：`sea`, `canal`, `mule` (`#routeSea`, `#routeCanal`, `#routeMule`)")
    md.append("- Nine city dots 九個城市點：廣州、黃埔、虎門、廈門、舟山、吳淞、大沽、北京、熱河")
    md.append("- Ten labels 十個標籤（九城＋長城外）")
    md.append("- Layers 圖層：sea / coast / river / canal / wall / route / imperial")
    md.append("")

    # -------------------------------------------------------- index-only
    md.append(f"## 9 · Only in `index.html` ／ 只見於 index.html（{D_INDEX}）")
    md.append("")
    hotspots = grab(index_src, "HOTSPOTS") or []
    secrets = grab(index_src, "SECRETS") or []
    thresholds = grab(index_src, "LEDGER_THRESHOLDS") or {}
    bands = grab(index_src, "ENDING_BANDS") or []
    stats = grab(index_src, "STATS") or []
    local_lines = grab(index_src, "LOCAL_LINES") or {}

    md.append(f"### 9.1 Secrets ／ 秘辛（{len(secrets)}）")
    md.append("")
    for s in secrets:
        md.append(f"- **{s.get('t', '')}** ／ {s.get('zh', '')} (`{s.get('id', '')}`)")
        md.append(f"  - How 做法：{s.get('how', '')}")
        md.append(f"  - 做法：{s.get('howZh', '')}")
    md.append("")
    md.append(f"### 9.2 Picture hotspots ／ 圖片熱點（{len(hotspots)}）")
    md.append("")
    for h in hotspots:
        md.append(f"- **{h.get('name', '')}** — {h.get('panel', '')} @ ({h.get('x')},{h.get('y')}) {h.get('w')}×{h.get('h')}")
        md.append(f"  - {h.get('t', '')}")
        md.append(f"  - {h.get('tZh', '')}")
    md.append("")
    md.append("### 9.3 Ledger thresholds ／ 點簿門檻")
    md.append("")
    for key, entries in thresholds.items():
        for e in entries:
            md.append(f"- `{key}` ≥ {e.get('v')} — {e.get('en', '')} ／ {e.get('zh', '')}")
    md.append("")
    md.append("### 9.4 Ending bands ／ 結局分帶")
    md.append("")
    for b in bands:
        md.append(f"- {b.get('v')} — {b.get('en', '')} ／ {b.get('zh', '')}")
    md.append("")
    md.append("### 9.5 Counters ／ 數值說明")
    md.append("")
    for s in stats:
        md.append(f"- **{s.get('t', '')}** — {s.get('en', '')}")
        md.append(f"  - {s.get('zh', '')}")
    md.append("")
    md.append("### 9.6 Local lines ／ 本地對白")
    md.append("")
    for scene, tones in local_lines.items():
        for tone, line in tones.items():
            md.append(f"- `{scene}` · {tone}")
            md.append(f"  - EN: {line.get('say') or line.get('en', '')}")
            if line.get("followup"):
                md.append(f"  - EN (follow-up): {line['followup']}")
            zh = line.get("zh") or line.get("sayZh")
            if zh:
                md.append(f"  - 中文: {zh}")
            fz = line.get("followupZh")
            if fz:
                md.append(f"  - 中文（接續）: {fz}")
    md.append("")

    # ------------------------------------------------------- revised scenes
    md.append(f"## 10 · Revised scenes ／ 修訂場次（{D_INDEX} → {D_INDEX_FINAL}）")
    md.append("")
    md.append("Scenes that exist in both files but changed. The full newer text is in section 3; "
              "this table records what moved.")
    md.append("")
    md.append("兩版都有、但內容有改動的場次。新全文見第 3 節，此表只記改動。")
    md.append("")
    md.append("| Scene 場次 | Choices then → now 選項 | New fields 新增欄位 |")
    md.append("|---|---|---|")
    for node_id in order:
        if node_id not in template_nodes or node_id not in index_nodes:
            continue
        old, new = template_nodes[node_id], index_nodes[node_id]
        if same_scene(old, new):
            continue
        added = sorted(set(new) - set(old))
        md.append(f"| `{node_id}` | {len(old.get('choices') or [])} → {len(new.get('choices') or [])} | "
                  + (", ".join(f"`{k}`" for k in added) if added else "text only 只改文字") + " |")
    md.append("")

    text = "\n".join(md) + "\n"
    with open(os.path.join(ROOT, "DATA-LEDGER.md"), "w", encoding="utf-8") as fh:
        fh.write(text)
    with open(os.path.join(DOCS, "DATA-LEDGER.md"), "w", encoding="utf-8") as fh:
        fh.write(text)

    with open(os.path.join(DOCS, "data-ledger.csv"), "w", encoding="utf-8", newline="") as fh:
        writer = csv.writer(fh)
        writer.writerow(["date", "kind", "id", "english", "chinese", "detail"])
        for row in rows:
            writer.writerow(row)

    write_html(os.path.join(DOCS, "DATA-LEDGER.md"), os.path.join(DOCS, "data-ledger.html"))
    print("wrote DATA-LEDGER.md, docs/DATA-LEDGER.md, docs/data-ledger.csv, docs/data-ledger.html")
    print("scenes", len(order), "choices", total_choices, "rows", len(rows))
    return 0


def write_html(md_path, html_path):
    src = open(md_path, encoding="utf-8").read().splitlines()

    def inline(t):
        t = html_mod.escape(t)
        t = re.sub(r"`([^`]+)`", r"<code>\1</code>", t)
        t = re.sub(r"\*\*([^*]+)\*\*", r"<strong>\1</strong>", t)
        return t

    out, i = [], 0
    while i < len(src):
        line = src[i]
        if line.startswith("```"):
            out.append("<pre><code>")
            i += 1
            while i < len(src) and not src[i].startswith("```"):
                out.append(html_mod.escape(src[i]))
                i += 1
            out.append("</code></pre>")
            i += 1
            continue
        if line.startswith("### "):
            out.append(f"<h3>{inline(line[4:])}</h3>")
        elif line.startswith("## "):
            out.append(f"<h2>{inline(line[3:])}</h2>")
        elif line.startswith("# "):
            out.append(f"<h1>{inline(line[2:])}</h1>")
        elif line.startswith("|"):
            rows = []
            while i < len(src) and src[i].startswith("|"):
                rows.append(src[i])
                i += 1
            cells = [[c.strip() for c in r.strip().strip("|").split("|")] for r in rows]
            head, body = cells[0], [r for r in cells[1:] if not set(r[0]) <= set("-: ")]
            out.append("<table><thead><tr>" + "".join(f"<th>{inline(c)}</th>" for c in head) + "</tr></thead><tbody>")
            for r in body:
                out.append("<tr>" + "".join(f"<td>{inline(c)}</td>" for c in r) + "</tr>")
            out.append("</tbody></table>")
            continue
        elif line.startswith("- "):
            out.append(f"<li>{inline(line[2:])}</li>")
        elif line.startswith("  - "):
            out.append(f"<li class='sub'>{inline(line[4:])}</li>")
        elif line.strip():
            out.append(f"<p>{inline(line)}</p>")
        i += 1

    page = """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><title>The Blue Vase · Data Ledger</title>
<style>
 body{margin:0;background:#efe4cc;color:#2b2622;font-family:"Palatino","Songti SC",Georgia,serif}
 main{max-width:1220px;margin:0 auto;padding:34px 28px 70px}
 h1{font-size:32px;border-bottom:2px solid #2b2622;padding-bottom:10px;margin:0 0 8px}
 h2{font-size:22px;color:#a63a2a;border-bottom:1px solid rgba(43,38,34,.35);padding-bottom:5px;margin:34px 0 8px}
 h3{font-size:16.5px;margin:24px 0 6px;color:#2f5d84}
 p{line-height:1.7;font-size:14.5px;margin:6px 0}
 li{line-height:1.6;font-size:13.5px;margin-left:18px}
 li.sub{list-style:none;margin-left:34px;color:#4a423a;font-size:12.5px}
 table{border-collapse:collapse;width:100%;margin:8px 0 16px;font-size:13px;background:#fffaf0}
 th,td{border:1px solid rgba(43,38,34,.45);padding:5px 8px;text-align:left;vertical-align:top}
 th{background:#f4e9d2}
 pre{background:#f6efdd;border:1px solid rgba(43,38,34,.3);padding:10px 12px;overflow:auto;font-size:12px}
 code{font-family:"SF Mono",Menlo,monospace;font-size:11.5px;background:#f6efdd;padding:1px 4px;border-radius:3px}
 pre code{background:none;padding:0}
 @media print{body{background:#fff}}
</style></head><body><main>
""" + "\n".join(out) + "\n</main></body></html>"
    with open(html_path, "w", encoding="utf-8") as fh:
        fh.write(page)
    print("wrote", os.path.relpath(html_path, ROOT))


if __name__ == "__main__":
    raise SystemExit(main())
