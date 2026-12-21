#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Shrink the bundled CJK font to what the game can ever put on screen.

The full Arial Unicode is 23 MB; a browser does not want to download that.
This keeps every character the story uses, every character GB2312 and Big5
can encode (so a typed 中文 answer still has glyphs), ASCII and the marks the
UI draws with, and writes the result over godot/assets/fonts/ArialUnicode.ttf.

    python3 tools/subset_font.py
"""

import os
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
FULL = os.path.join(ROOT, "artifacts", "fonts", "ArialUnicode-full.ttf")
TARGET = os.path.join(ROOT, "godot", "assets", "fonts", "ArialUnicode.ttf")
TEXT = os.path.join(HERE, "fonts", "charset.txt")

SOURCES = [
    "godot/data/nodes.json",
    "godot/data/meta.json",
    "godot/scripts/lines.gd",
    "godot/scripts/main.gd",
    "godot/scripts/game.gd",
]

EXTRA = "·—–…「」『』《》〈〉、。，！？：；（）【】〔〕・‧※～％＋－×÷＝⟡↻✕◆◇✦✧貢職一二三四五六七八九十両"


def main() -> int:
    if not os.path.exists(FULL):
        print("missing the full face:", FULL)
        return 1
    chars = set()
    for rel in SOURCES:
        chars |= set(open(os.path.join(ROOT, rel), encoding="utf-8").read())
    for hi in range(0xA1, 0xFF):
        for lo in range(0xA1, 0xFF):
            two = bytes([hi, lo])
            for codec in ("gb2312", "big5"):
                try:
                    chars.add(two.decode(codec))
                except Exception:
                    pass
    chars |= {chr(c) for c in range(0x20, 0x7F)}
    chars |= set(EXTRA)
    chars = {c for c in chars if c.isprintable() and not c.isspace()} | {" "}
    os.makedirs(os.path.dirname(TEXT), exist_ok=True)
    with open(TEXT, "w", encoding="utf-8") as fh:
        fh.write("".join(sorted(chars)))
    print("characters kept :", len(chars))
    cmd = [sys.executable, "-m", "fontTools.subset", FULL,
           "--text-file=" + TEXT, "--output-file=" + TARGET,
           "--layout-features=*", "--glyph-names", "--symbol-cmap",
           "--legacy-cmap", "--notdef-glyph", "--notdef-outline",
           "--recommended-glyphs", "--name-IDs=*"]
    subprocess.check_call(cmd)
    print("wrote           :", TARGET, "%.1f MB" % (os.path.getsize(TARGET) / 1e6))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
