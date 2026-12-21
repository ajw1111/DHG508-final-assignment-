#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Rebuild the Godot data from `index.html` — the 29-scene build.

`template.html` (27 scenes) was the earlier source; this script switches the
Godot project to the later build, which adds two scenes, twelve choices, the
picture hotspots, the secrets, the court's ledger, the ending bands, the tone
bible and the local lines.

    python3 tools/extract_index_data.py
"""

import json
import re
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
sys.path.insert(0, HERE)

import extract_godot_data as webgame  # noqa: E402

INDEX = os.path.join(ROOT, "index.html")
OUT = os.path.join(ROOT, "godot")
DATA = os.path.join(OUT, "data")
PLATES = os.path.join(OUT, "assets", "plates")


def grab(src, name, default=None):
    try:
        return webgame.grab_literal(src, name)
    except Exception:
        return default


# --------------------------------------------------------------------------
# the three ways of seeing a scene: first-person, bird's-eye, scroll
# --------------------------------------------------------------------------
VIEW_CLASSES = [
    ("fp", "stageFp", "第一人稱", "First-person"),
    ("plan", "stagePlan", "鳥瞰", "Bird's-eye"),
    ("scroll", "stageScroll", "畫卷", "Scroll"),
]


def panel_window(src, pid):
    start = src.find('id="%s"' % pid)
    if start < 0:
        return ""
    nxt = re.search(r'id="p[A-Z][A-Za-z]*"', src[start + 10:])
    return src[start:start + 10 + nxt.start()] if nxt else src[start:]


def stage_block(window, css_class):
    """The markup of one stage within a panel (cut at the next stage)."""
    m = re.search(r'<div class="%s"' % css_class, window)
    if not m:
        return ""
    start = m.start()
    nxt = re.search(r'<div class="stage(?:Fp|Plan|Scroll)"', window[start + 10:])
    return window[start:start + 10 + nxt.start()] if nxt else window[start:]


def stage_aria(block):
    m = re.search(r'<div class="pcap[^"]*"[^>]*>(.*?)</div>', block, re.S)
    if m:
        text = re.sub(r"<[^>]+>", "", m.group(1))
        return text.replace("&amp;", "&").strip()
    m = re.search(r'<div class="sceneArt"[^>]*aria-label="([^"]+)"', block)
    return m.group(1).replace("&amp;", "&") if m else ""


def tidy_svg(svg):
    """An inline SVG relies on the page's CSS for a few things the engine
    cannot read: the speaking halo is invisible until a figure is named, and
    the plan labels take their face and outline from classes.  Bake the
    visible defaults in and drop the halo entirely."""
    svg = re.sub(r'<[a-zA-Z]+[^>]*\bclass="(?:halo|glow)"[^>]*/>', '', svg)
    svg = svg.replace(
        'class="planLbl"',
        'class="planLbl" fill="#2b2622" font-family="Georgia, serif" '
        'font-size="15" stroke="#f6edd8" stroke-width="2.4" '
        'stroke-linejoin="round" paint-order="stroke"',
    )
    svg = svg.replace(
        'class="planLblEn"',
        'class="planLblEn" fill="#6b6156" font-family="Georgia, serif" '
        'font-size="9.5" letter-spacing="1.6" stroke="#f6edd8" '
        'stroke-width="2" stroke-linejoin="round" paint-order="stroke"',
    )
    if "xmlns=" not in svg:
        svg = svg.replace("<svg ", '<svg xmlns="http://www.w3.org/2000/svg" ', 1)
    return svg


def extract_views(src, panel_key, plates, captions):
    """meta.views: for the four panels that offer more than one view, the
    files and caption of each, in the order the page's buttons give them."""
    views = {}
    drawn = []
    for pid in panel_key:
        window = panel_window(src, pid)
        if not window:
            continue
        key = panel_key[pid]
        entries = []
        for vid, css_class, zh, en in VIEW_CLASSES:
            block = stage_block(window, css_class)
            if not block:
                continue
            caption = stage_aria(block) or captions.get(key, "")
            if vid == "scroll":
                files = list(plates.get(key, []))
            else:
                m = re.search(r"<svg\b.*?</svg>", block, re.S)
                if not m:
                    continue
                name = "%s_%s.svg" % (pid.lower(), vid)
                target = os.path.join(PLATES, name)
                with open(target, "w", encoding="utf-8") as fh:
                    fh.write(tidy_svg(m.group(0)))
                drawn.append(target)
                files = ["res://assets/plates/" + name.replace(".svg", ".png")]
            if files:
                entries.append({"id": vid, "zh": zh, "en": en,
                                "files": files, "caption": caption})
        if len(entries) > 1:
            views[key] = entries
    if drawn:
        # the plan views carry <text>; the engine's SVG importer draws none,
        # so each stage is rendered by the browser and the SVG removed
        import subprocess
        script = os.path.join(HERE, "render_svgs.mjs")
        subprocess.run(["node", script] + drawn, check=True, cwd=ROOT)
        pngs = [target.replace(".svg", ".png") for target in drawn]
        _shrink(pngs)
        boxes = {}
        for png in pngs:
            side = png + ".figures.json"
            if os.path.exists(side):
                with open(side, encoding="utf-8") as fh:
                    boxes["res://" + os.path.relpath(png, OUT).replace(os.sep, "/")] = json.load(fh)
                os.remove(side)
        for entries in views.values():
            for entry in entries:
                for path in entry["files"]:
                    if path in boxes:
                        entry["figures"] = boxes[path]
    return views


def _shrink(pngs):
    """Flat vector art: 256 colours is lossless enough and a quarter of the
    weight, which keeps the exported .pck inside Cloudflare's 25 MiB cap."""
    try:
        from PIL import Image
    except ImportError:
        return
    for path in pngs:
        if not os.path.exists(path):
            continue
        im = Image.open(path).convert("RGB")
        im.quantize(colors=256, method=Image.MEDIANCUT).save(path, optimize=True)


def main() -> int:
    src = open(INDEX, encoding="utf-8").read()

    raw = grab(src, "NODES")
    nodes = {}
    for key, value in raw.items():
        cleaned = webgame.clean_node(value)
        if cleaned:
            nodes[key] = cleaned

    panel_key = grab(src, "PANELKEY")
    if os.path.isdir(PLATES):
        for old in os.listdir(PLATES):
            if old.endswith((".jpg", ".png", ".svg")):
                os.remove(os.path.join(PLATES, old))
        # the .import sidecar of a picture that no longer exists is a warning
        for old in os.listdir(PLATES):
            if old.endswith(".import"):
                target = os.path.join(PLATES, old[:-len(".import")])
                if not os.path.exists(target):
                    os.remove(os.path.join(PLATES, old))
    plates = webgame.extract_plates(src, panel_key)
    portrait = webgame.extract_portrait()
    captions = {panel_key.get(k, k): v for k, v in webgame.extract_captions(src).items()}
    # the first-person panels (the court, the wharf) carry no .pcap: their
    # aria-label is the caption the page's own reader is given
    for pid, key in panel_key.items():
        if key in captions:
            continue
        start = src.find('id="%s"' % pid)
        if start < 0:
            continue
        window = src[start:start + 4000]
        m = re.search(r'aria-label="([^"]+)"', window)
        if m:
            captions[key] = m.group(1).replace("&amp;", "&")
    views = extract_views(src, panel_key, plates, captions)
    route_map = webgame.extract_map(src)

    simvoice = grab(src, "SIMVOICE", {}) or {}
    speak = grab(src, "SPEAK", {}) or {}
    voices = dict(simvoice)
    for role, cue in speak.items():
        if role in voices:
            voices[role].setdefault("mv", cue.get("mv", ""))
            voices[role].setdefault("mp", cue.get("mp", 40))
        else:
            voices[role] = {
                "mv": cue.get("mv", "Daniel"), "mp": cue.get("mp", 40),
                "prefs": cue.get("prefs", ["en-GB", "en"]),
                "lines": cue.get("lines", []),
            }

    gifts = [
        {"id": "vase", "n": "Blue Glass Vase 藍玻璃瓶", "nZh": "藍玻璃瓶"},
        {"id": "telescope", "n": "Astronomical Telescope 天文望遠鏡", "nZh": "天文望遠鏡"},
        {"id": "clock", "n": "London Bracket Clock 倫敦座鐘", "nZh": "倫敦座鐘"},
        {"id": "snuffbox", "n": "Silver Snuffbox 銀鼻煙盒", "nZh": "銀鼻煙盒"},
        {"id": "porcelain", "n": "Wedgwood Porcelain 威基伍德瓷", "nZh": "威基伍德瓷器"},
        {"id": "airpump", "n": "Model Air-Pump 抽氣機模型", "nZh": "抽氣機模型"},
    ]

    meta = {
        "title": "The Blue Vase · 藍瓶貢使",
        "deadline": 52,
        "gifts": gifts,
        "panels": panel_key,
        "plates": plates,
        "views": views,
        "captions": captions,
        "portrait": portrait,
        "voices": voices,
        "react": grab(src, "REACT", {}),
        "refs": grab(src, "REFS", {}),
        "reflinks": grab(src, "REFLINKS", {}),
        "hotspots": grab(src, "HOTSPOTS", []),
        "secrets": grab(src, "SECRETS", []),
        "ledgerThresholds": grab(src, "LEDGER_THRESHOLDS", {}),
        "endingBands": grab(src, "ENDING_BANDS", []),
        "stats": grab(src, "STATS", []),
        "toneWords": grab(src, "TONE_WORDS", {}),
        "localLines": grab(src, "LOCAL_LINES", {}),
        "cues": speak,
        "start": "intro",
    }

    os.makedirs(DATA, exist_ok=True)
    with open(os.path.join(DATA, "nodes.json"), "w", encoding="utf-8") as fh:
        json.dump(nodes, fh, ensure_ascii=False, indent=1)
    with open(os.path.join(DATA, "meta.json"), "w", encoding="utf-8") as fh:
        json.dump(meta, fh, ensure_ascii=False, indent=1)
    with open(os.path.join(DATA, "map.json"), "w", encoding="utf-8") as fh:
        json.dump(route_map, fh, ensure_ascii=False, indent=1)

    choices = sum(len(n.get("choices") or []) for n in nodes.values())
    print("scenes   :", len(nodes))
    print("choices  :", choices)
    print("hotspots :", len(meta["hotspots"]))
    print("secrets  :", len(meta["secrets"]))
    print("plates   :", len(plates))
    print("wrote godot/data/{nodes,meta,map}.json and the plates")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
