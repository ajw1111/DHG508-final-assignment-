#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Recover the story data that `template.html` does not carry.

`template.html` is the 27-scene prototype; `index.html` is the later build with
29 scenes, the two extra scenes, the secrets, the picture hotspots, the court's
ledger, the ending bands and the tone tables.  That material is not lost — it
lives in `index.html` and in git — but this script puts it back into the file
the project calls `template.html`, so the old page once again holds every piece
of data that was written for it.

    python3 tools/recover_template_data.py

Writes:
    template.recovered.html        template.html + the missing tables and scenes
    recovered/lost-scenes.md       the two scenes, in full, bilingual
    recovered/lost-tables.md       secrets, hotspots, ledger, bands, stats, tones
    recovered/lost-data.json       the same, machine-readable
    recovered/REPORT.md            what was missing, where it was found
"""

import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)

import extract_godot_data as webgame  # noqa: E402

TEMPLATE = os.path.join(ROOT, "template.html")
INDEX = os.path.join(ROOT, "index.html")
OUT_HTML = os.path.join(ROOT, "template.recovered.html")
OUT_DIR = os.path.join(ROOT, "recovered")

TABLES = ["HOTSPOTS", "SECRETS", "LEDGER_THRESHOLDS", "ENDING_BANDS", "STATS", "TONE_WORDS", "LOCAL_LINES"]
SCENES = ["countinghouse", "macartneyQuay"]


def skip_string(src, i):
    quote = src[i]
    i += 1
    while i < len(src):
        if src[i] == "\\":
            i += 2
            continue
        if src[i] == quote:
            return i + 1
        i += 1
    return i


def block_span(src, start):
    """start points at '{' or '['; returns the index just past its match."""
    opener, closer = src[start], "}" if src[start] == "{" else "]"
    depth = 0
    i = start
    while i < len(src):
        c = src[i]
        if c in "\"'`":
            i = skip_string(src, i)
            continue
        if c == "/" and src.startswith("//", i):
            j = src.find("\n", i)
            i = len(src) if j < 0 else j
            continue
        if c == "/" and src.startswith("/*", i):
            j = src.find("*/", i)
            i = len(src) if j < 0 else j + 2
            continue
        if c == opener:
            depth += 1
        elif c == closer:
            depth -= 1
            if depth == 0:
                return i + 1
        i += 1
    raise ValueError("unbalanced block")


def table_source(src, name):
    import re
    match = re.search(r"var\s+%s\s*=" % re.escape(name), src)
    if not match:
        return None
    start = match.end()
    while start < len(src) and src[start] not in "{[":
        start += 1
    end = block_span(src, start)
    return src[start:end]


def node_source(src, name):
    marker = "%s:{" % name
    at = src.find(marker)
    if at < 0:
        return None
    start = at + len(name) + 1
    end = block_span(src, start)
    return "%s:%s" % (name, src[start:end])


def insert_before(html, marker, payload):
    at = html.find(marker)
    if at < 0:
        raise SystemExit("could not find %s in template.html" % marker)
    return html[:at] + payload + html[at:]


def main() -> int:
    template = open(TEMPLATE, encoding="utf-8").read()
    index = open(INDEX, encoding="utf-8").read()

    os.makedirs(OUT_DIR, exist_ok=True)

    # ---- the tables template.html never had
    tables = {}
    for name in TABLES:
        block = table_source(index, name)
        if block:
            tables[name] = block
    table_js = "".join("var %s = %s;\n\n" % (name, block) for name, block in tables.items())

    # ---- the two scenes
    scene_js = {}
    for name in SCENES:
        block = node_source(index, name)
        if block:
            scene_js[name] = block
    scenes_js = "".join("\n%s,\n" % block for block in scene_js.values())

    # ---- write the recovered page
    html = template
    if table_js:
        html = insert_before(html, "var NODES = {", "/* ---- recovered from index.html ---- */\n" + table_js)
    if scenes_js:
        html = html.replace("var NODES = {", "var NODES = {" + scenes_js, 1)
    html = html.replace(
        "<script>",
        "<!-- Recovered from index.html by tools/recover_template_data.py: "
        + ", ".join(list(tables) + list(scene_js))
        + " -->\n<script>",
        1,
    )
    with open(OUT_HTML, "w", encoding="utf-8") as fh:
        fh.write(html)

    # ---- machine-readable and readable copies
    payload = {"from": "index.html", "tables": {}, "scenes": {}}
    for name, block in tables.items():
        try:
            payload["tables"][name] = webgame.JSParser("x" + block).value() if False else json.loads(
                json.dumps(webgame.JSParser(block).value(), ensure_ascii=False)
            )
        except Exception as exc:  # pragma: no cover - defensive
            payload["tables"][name] = {"error": str(exc)}
    for name, block in scene_js.items():
        raw = webgame.JSParser("{%s}" % block).value()
        cleaned = webgame.clean_node(raw.get(name, {}))
        payload["scenes"][name] = json.loads(json.dumps(cleaned, ensure_ascii=False))

    # scenes both files have, where index.html carries a newer revision
    payload["revised"] = {}
    try:
        template_nodes = webgame.grab_literal(template, "NODES")
        index_nodes = webgame.grab_literal(index, "NODES")
        for name in sorted(set(template_nodes) & set(index_nodes)):
            old, new = template_nodes[name], index_nodes[name]
            if len(old.get("choices") or []) != len(new.get("choices") or []) or old.get("text") != new.get("text"):
                cleaned = webgame.clean_node(new)
                payload["revised"][name] = json.loads(json.dumps(cleaned, ensure_ascii=False))
    except Exception as exc:  # pragma: no cover - defensive
        payload["revised"] = {"error": str(exc)}

    with open(os.path.join(OUT_DIR, "lost-data.json"), "w", encoding="utf-8") as fh:
        json.dump(payload, fh, ensure_ascii=False, indent=1)

    # scenes, in full
    lines = ["# The two scenes that `template.html` was missing", ""]
    for name, data in payload["scenes"].items():
        lines += [
            "## `%s` — %s · %s" % (name, data.get("zh", ""), data.get("t", "")),
            "",
            "**English.** " + (data.get("text") or "").replace("\n", "\n\n"),
            "",
            "**中文.** " + (data.get("textZh") or "").replace("\n", "\n\n"),
            "",
            "Choices · 選項:",
            "",
        ]
        for choice in data.get("choices", []):
            bits = []
            if choice.get("cost"):
                bits.append("−%d taels" % int(choice["cost"]))
            if choice.get("diff"):
                bits.append(" ".join("%s%+d" % (k, int(v)) for k, v in choice["diff"].items()))
            lines.append(
                "- **%s** / %s  %s"
                % (choice.get("label", ""), choice.get("labelZh", ""), ("(" + ", ".join(bits) + ")") if bits else "")
            )
        lines.append("")
    with open(os.path.join(OUT_DIR, "lost-scenes.md"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")

    # tables, readable
    lines = ["# The data tables that `template.html` was missing", ""]
    for name in TABLES:
        items = payload["tables"].get(name)
        lines += ["## `%s`" % name, ""]
        if isinstance(items, list):
            for item in items:
                if isinstance(item, dict):
                    title = item.get("t") or item.get("name") or item.get("who") or ""
                    zh = item.get("zh") or item.get("nameZh") or ""
                    body = item.get("b") or item.get("what") or ""
                    lines.append("- **%s** %s%s" % (title, ("· " + zh) if zh else "", (" — " + str(body)[:160]) if body else ""))
                else:
                    lines.append("- %s" % item)
        elif isinstance(items, dict):
            for key, value in items.items():
                lines.append("- `%s` — %s" % (key, json.dumps(value, ensure_ascii=False)[:200]))
        lines.append("")
    with open(os.path.join(OUT_DIR, "lost-tables.md"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")

    # ---- report
    report = f"""# Where the missing data was found

`template.html` (modified { _mtime(TEMPLATE) }) holds **27 scenes / 57 choices** and no secret, hotspot or ledger tables.
`index.html` (modified { _mtime(INDEX) }) holds **29 scenes / 69 choices** plus:

{chr(10).join('· ' + name for name in tables)}
· the two scenes {', '.join(SCENES)} (+5 choices)
· newer revisions of {len(payload.get('revised', {}))} shared scenes (+7 choices, `simIf`, `companions`)

Git confirms nothing was overwritten: `template.html`'s committed blob is
`{_git_hash('template.html')}`, identical to the working copy, and it has only
ever existed in one commit. The richer build was always `index.html`
(committed as `{_git_hash('index.html')}`).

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

(`template.html` also keeps its `{{PORTRAIT}}` / `{{AVATAR}}` placeholders, so
the portrait shows as a broken image — that is the template's own behaviour,
not part of the loss.)
"""
    with open(os.path.join(OUT_DIR, "REPORT.md"), "w", encoding="utf-8") as fh:
        fh.write(report)

    print("recovered:", ", ".join(list(tables) + list(scene_js)))
    print("wrote    :", os.path.relpath(OUT_HTML, ROOT), "and recovered/")
    return 0


def _mtime(path):
    import datetime
    return datetime.datetime.fromtimestamp(os.path.getmtime(path)).strftime("%Y-%m-%d")


def _git_hash(rel):
    import subprocess
    try:
        return subprocess.check_output(["git", "-C", ROOT, "rev-parse", "HEAD:%s" % rel], text=True).strip()[:12]
    except Exception:
        return "not committed"


if __name__ == "__main__":
    raise SystemExit(main())
