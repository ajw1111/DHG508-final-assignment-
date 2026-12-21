# -*- coding: utf-8 -*-
"""The extractor is a program too: parse the page, and prove the data on disk
is exactly what `index.html` says, not what we remember it saying.
"""

import importlib.util
import json
import os
import re

import pytest

ALLOWED_SPECIAL = {"journeyAuto", "journeyNext", "restart"}


@pytest.fixture(scope="module")
def extractor(root):
    spec = importlib.util.spec_from_file_location(
        "extract_godot_data", os.path.join(root, "tools", "extract_godot_data.py")
    )
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    module.src = open(module.BUILT, encoding="utf-8").read()
    return module


def _as_json(value):
    return json.loads(json.dumps(value, ensure_ascii=False))


def test_index_still_holds_29_scenes(extractor):
    raw = extractor.grab_literal(extractor.src, "NODES")
    cleaned = {k: extractor.clean_node(v) for k, v in raw.items()}
    cleaned = {k: v for k, v in cleaned.items() if v}
    assert len(cleaned) == 29
    choices = sum(len(n.get("choices", [])) for n in cleaned.values())
    assert choices == 69, f"index.html now has {choices} choices"


def test_committed_data_matches_the_index(extractor, nodes):
    raw = extractor.grab_literal(extractor.src, "NODES")
    for node_id, value in raw.items():
        cleaned = extractor.clean_node(value)
        assert cleaned is not None
        assert _as_json(cleaned) == nodes[node_id], (
            f"{node_id} in data/nodes.json has drifted from index.html — "
            "re-run tools/extract_index_data.py"
        )


def test_every_choice_leads_somewhere(nodes):
    for node_id, node in nodes.items():
        for index, choice in enumerate(node.get("choices", [])):
            target = ""
            if "nextFn" in choice:
                spec = choice["nextFn"]
                target = str(spec.get("id", "")) if spec.get("kind") == "node" else "route/expr"
            elif choice.get("next") is not None:
                target = str(choice["next"])
            if target == "" and choice.get("next") is None and choice.get("gamble"):
                # a side bet: the scene waits for your real answer, so it
                # needs no destination of its own
                continue
            if target == "":
                target = str(node.get("askNext", ""))
            assert target, f"{node_id} choice {index} has no destination"
            if target not in ALLOWED_SPECIAL and target != "route/expr":
                assert target in nodes, f"{node_id} → missing scene {target}"


def test_route_map_is_whole(root):
    with open(os.path.join(root, "godot", "data", "map.json"), encoding="utf-8") as fh:
        route_map = json.load(fh)
    assert (route_map["width"], route_map["height"]) == (760, 620)
    for road in ("sea", "canal", "mule"):
        assert route_map["routes"][road], f"the {road} road has no geometry"
        assert len(route_map["routes"][road][0]) > 20, f"the {road} road is a stub"
    assert len(route_map["dots"]) == 9, "the map should name nine cities"
    assert len(route_map["labels"]) == 10
    assert route_map["coast"] and route_map["sea"]


def test_every_panel_has_a_plate_and_a_caption(root, meta):
    for panel, files in meta["plates"].items():
        assert files, f"panel {panel} has no plate"
        for path in files:
            local = path.replace("res://", "")
            assert os.path.exists(os.path.join(root, "godot", local)), f"missing {path}"
        assert meta["captions"].get(panel), f"panel {panel} has no caption"
    portrait = meta["portrait"].replace("res://", "")
    assert os.path.exists(os.path.join(root, "godot", portrait))


def test_font_has_every_glyph_the_story_needs(root, nodes, meta):
    """The web build ships a subset font; a missing glyph is a box on screen."""
    from fontTools.ttLib import TTFont

    font = TTFont(os.path.join(root, "godot", "assets", "fonts", "ArialUnicode.ttf"))
    cmap = font.getBestCmap()
    text = []
    for node in nodes.values():
        for key in ("t", "zh", "text", "textZh", "histNote", "histZh"):
            text.append(str(node.get(key, "")))
        for choice in node.get("choices", []):
            for key in ("label", "labelZh", "hint", "hintZh"):
                text.append(str(choice.get(key, "")))
        for turn in node.get("sim", []):
            for key in ("say", "en", "zh", "gloss"):
                text.append(str(turn.get(key, "")))
    for ref in meta["refs"]["zh"] + meta["refs"]["en"]:
        text.extend([ref.get("t", ""), ref.get("b", ""), ref.get("cite", "")])
    for views in meta.get("views", {}).values():
        for view in views:
            text.append(view.get("caption", ""))
    missing = sorted({ch for ch in "".join(text) if not ch.isspace() and ord(ch) not in cmap})
    assert not missing, f"the subset font lacks: {''.join(missing)}"


def test_view_panels_offer_first_person_plan_and_scroll(root, meta):
    """The court, East India House, the yamen and the tent are seen three
    ways in index.html; the Godot build must carry all three."""
    for panel in ("court", "eic", "yamen", "tent"):
        views = meta.get("views", {}).get(panel, [])
        assert [v["id"] for v in views] == ["fp", "plan", "scroll"], panel
        for view in views:
            assert view["caption"], f"{panel}/{view['id']} has no caption"
            assert view["zh"] and view["en"], f"{panel}/{view['id']} is not bilingual"
            for path in view["files"]:
                local = path.replace("res://", "")
                assert os.path.exists(os.path.join(root, "godot", local)), f"missing {path}"


def test_meta_tables_are_complete(meta):
    assert len(meta["gifts"]) == 6
    for lang in ("en", "zh"):
        assert len(meta["refs"][lang]) >= 6, "six references at least, in both languages"
        assert meta["reflinks"][lang], "inline reference terms are missing"
    for tone in ("humble", "flatter", "proud", "trade", "threat", "both", "none"):
        assert tone in meta["react"], f"the tone {tone} has no reaction"


def test_inline_reference_terms_exist_in_the_prose(nodes, meta):
    """A link that never matches is dead weight: at least one must be used."""
    prose = " ".join(
        str(node.get(key, "")) for node in nodes.values() for key in ("text", "histNote", "textZh", "histZh")
    )
    used = 0
    for entry in meta["reflinks"]["en"]:
        for term in entry["terms"]:
            if re.search(r"\b%s\b" % re.escape(term), prose):
                used += 1
                break
    assert used >= 4, f"only {used} inline reference families ever appear in the text"
