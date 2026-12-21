# -*- coding: utf-8 -*-
"""The terminal port: template.html played as a Python script."""

import os
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if ROOT not in sys.path:
    sys.path.insert(0, ROOT)

import template_game  # noqa: E402


def test_every_scene_is_read_from_template_html(root):
    nodes = template_game.load_nodes(os.path.join(root, "template.html"))
    assert len(nodes) == 27
    assert nodes["intro"]["zh"] == "序 · 倫敦"


def test_free_answers_are_read_for_their_tone():
    game = template_game.Game({})
    assert game.analyze("I kneel and beg for your gracious pardon") == "humble"
    assert game.analyze("We ask for equal trade in the ports") == "trade"
    assert game.analyze("trade and war, both at once") == "both"
    assert game.analyze("請求通商，增開口岸") == "trade"
    assert game.analyze("the weather is fine") == "none"


def test_the_ending_arithmetic_matches_the_web_game():
    game = template_game.Game({})
    game.s.update({"favor": 90, "face": 60, "day": 20, "centrepiece": "vase", "kowtow": "full"})
    assert game.court_score() == 90 * 2 + 60 + 10 + 8 + 6
    assert game.band() == "endA"
    game.s.update({"favor": 5, "face": 10, "day": 60, "centrepiece": None, "kowtow": None})
    assert game.band() == "endD"


def test_auto_play_walks_to_a_real_ending(root):
    result = subprocess.run(
        [sys.executable, os.path.join(root, "template_game.py"), "--auto", "--seed", "3"],
        capture_output=True, text=True, timeout=120, cwd=root,
    )
    assert result.returncode == 0, result.stderr
    assert "Ending: end" in result.stdout
    assert "Historical note:" in result.stdout
