# -*- coding: utf-8 -*-
"""The rules of evidence behind the game.

Every historical statement the game leans on is registered in
`research/claims.json` with one of three grades:

    據    attested     — a named source says so, with a locator
    推斷  inferred     — reconstructed from attested material; needs a basis,
                         and may not masquerade as certain
    設    dramatised   — invented for play; flagged, and kept out of the
                         historical notes

These tests are the gate: a claim without a locator, an inference without a
basis, or an invented character quoted as history fails the build.
"""

import datetime
import re

import pytest

GRADES = {"據", "推斷", "設"}
LOCATOR_HINT = re.compile(r"(p\.|pp\.|ch\.|vols?\.|fol\.|s\.v\.)", re.I)
CERTAINTY = re.compile(
    r"(確鑿|鐵證|證明|無疑|必係|certainly|proves|proves that|undoubtedly|definitely)",
    re.I,
)


def _date(value: str) -> datetime.date:
    return datetime.date.fromisoformat(value)


@pytest.fixture(scope="module")
def registry(claims):
    return claims["claims"]


def test_registry_has_claims(registry):
    assert len(registry) >= 10, "the registry should cover the whole story"


def test_ids_are_unique(registry):
    ids = [c["id"] for c in registry]
    assert len(ids) == len(set(ids))


def test_claim_shape(registry):
    for claim in registry:
        assert claim["grade"] in GRADES, f"{claim['id']} has no grade"
        assert claim["claim_en"].strip() and claim["claim_zh"].strip()
        assert _date(claim["date"]), "every claim needs a date to sit against the cutoff"
        assert isinstance(claim["nodes"], list) and claim["nodes"]


def test_attested_claims_carry_a_locator(registry):
    for claim in registry:
        if claim["grade"] != "據":
            continue
        locator = claim.get("locator", "")
        assert locator, f"{claim['id']} is attested but has no locator"
        assert LOCATOR_HINT.search(locator), (
            f"{claim['id']} locator lacks a page/chapter reference: {locator!r}"
        )
        assert re.search(r"\b(1[6-9]\d\d|20\d\d)\b", locator), (
            f"{claim['id']} locator does not name a dated source: {locator!r}"
        )


def test_inferred_claims_carry_a_basis_and_do_not_claim_certainty(registry):
    for claim in registry:
        if claim["grade"] != "推斷":
            continue
        basis = claim.get("basis", "")
        assert len(basis) >= 60, (
            f"{claim['id']} is an inference and needs a real basis, not a nod"
        )
        text = claim["claim_en"] + " " + claim["claim_zh"]
        assert not CERTAINTY.search(text), (
            f"{claim['id']} is only inferred but asserts certainty"
        )


def test_dramatised_claims_are_flagged(registry):
    for claim in registry:
        if claim["grade"] != "設":
            continue
        assert claim.get("dramatised") is True, f"{claim['id']} is invented but not flagged"
        assert claim.get("in_game_only") is True, f"{claim['id']} must stay in the game"
        assert claim.get("names"), f"{claim['id']} needs the names to keep out of the notes"


def test_invented_characters_stay_out_of_the_historical_notes(registry, nodes):
    """The histNote blocks are for history; Harlow and Punqua are not in them."""
    for claim in registry:
        if claim["grade"] != "設":
            continue
        names = claim.get("names", [])
        for node_id in claim["nodes"]:
            note = nodes[node_id].get("histNote", "") + nodes[node_id].get("histZh", "")
            for name in names:
                assert name not in note, (
                    f"{node_id}'s historical note names the invented {name}"
                )


def test_dates_respect_the_cutoff(registry, claims):
    cutoff = _date(claims["cutoff"]["attested_until"])
    for claim in registry:
        when = _date(claim["date"])
        if when > cutoff:
            assert claim.get("retrospective") is True, (
                f"{claim['id']} is dated {claim['date']}, after the cutoff, "
                "and is not marked retrospective"
            )
        else:
            assert not claim.get("retrospective"), (
                f"{claim['id']} is inside the cutoff but marked retrospective"
            )


def test_retrospective_claims_belong_in_the_notes_only(registry, nodes):
    for claim in registry:
        if not claim.get("retrospective"):
            continue
        assert claim.get("allowed_in") == ["histNote"], (
            f"{claim['id']} may only appear in a historical note"
        )
        for node_id in claim["nodes"]:
            node = nodes[node_id]
            for field in ("text", "textZh"):
                assert re.search(r"\b1[89]\d\d\b", node.get(field, "")) is None, (
                    f"{node_id}.{field} mentions a year in the scene's own present"
                )


def test_every_claim_points_at_real_scenes(registry, nodes):
    for claim in registry:
        for node_id in claim["nodes"]:
            assert node_id in nodes, f"{claim['id']} cites the missing scene {node_id}"
