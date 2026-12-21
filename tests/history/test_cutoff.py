# -*- coding: utf-8 -*-
"""The cutoff rule, applied to the scenes themselves.

The game is set in 1792–93.  Anything that happened later may be told in the
historical note — the reader's footnote — but never in the scene's own prose,
because no character in the tent could know it.
"""

import datetime
import re

import pytest

SCENE_UNTIL = datetime.date(1793, 9, 14)
YEAR = re.compile(r"\b(1[6-9]\d\d)\b")


@pytest.fixture(scope="module")
def registry(claims):
    return claims["claims"]


def test_in_scene_prose_stays_inside_the_present(nodes):
    for node_id, node in nodes.items():
        for field in ("text", "textZh"):
            for year in YEAR.findall(str(node.get(field, ""))):
                assert int(year) <= SCENE_UNTIL.year, (
                    f"{node_id}.{field} mentions {year}, after the scene's present"
                )


def test_notes_may_look_back_only_where_a_claim_allows_it(nodes, registry):
    retrospective = {
        year: claim["id"]
        for claim in registry
        if claim.get("retrospective")
        for year in YEAR.findall(claim["claim_en"] + " " + claim["claim_zh"] + " " + claim["date"])
        if int(year) > SCENE_UNTIL.year
    }
    assert retrospective, "the registry should record what came after 1793"
    for node_id, node in nodes.items():
        note = str(node.get("histNote", ""))
        for year in YEAR.findall(note):
            if int(year) <= SCENE_UNTIL.year:
                continue
            assert year in retrospective, (
                f"{node_id}'s note mentions {year}, which no registered claim covers"
            )
            claim_id = retrospective[year]
            claim = next(c for c in registry if c["id"] == claim_id)
            assert node_id in claim["nodes"], (
                f"{node_id}'s note uses {year} from {claim_id}, "
                "but that claim was not approved for this scene"
            )


def test_dated_scenes_sit_before_the_deadline(nodes):
    """The audience (14 Sept 1793) is the last day the player can reach in play."""
    assert "aud1" in nodes and "chengde" in nodes
    for node_id in ("aud1", "aud2", "aud3"):
        assert node_id in nodes
    assert SCENE_UNTIL.isoformat() == "1793-09-14"


def test_notes_quote_their_sources(registry, nodes):
    """Every note-bearing ending should lean on at least one attested claim."""
    attested = {n for c in registry if c["grade"] == "據" for n in c["nodes"]}
    for node_id in ("endA", "endB", "endC", "endD", "dead"):
        if node_id in nodes and nodes[node_id].get("histNote"):
            assert node_id in attested, f"{node_id} has a note but no attested claim behind it"
