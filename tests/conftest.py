import json
import os
import sys

import pytest

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
if ROOT not in sys.path:
    sys.path.insert(0, ROOT)


@pytest.fixture(scope="session")
def root() -> str:
    return ROOT


@pytest.fixture(scope="session")
def nodes() -> dict:
    with open(os.path.join(ROOT, "godot", "data", "nodes.json"), encoding="utf-8") as fh:
        return json.load(fh)


@pytest.fixture(scope="session")
def meta() -> dict:
    with open(os.path.join(ROOT, "godot", "data", "meta.json"), encoding="utf-8") as fh:
        return json.load(fh)


@pytest.fixture(scope="session")
def claims() -> dict:
    with open(os.path.join(ROOT, "research", "claims.json"), encoding="utf-8") as fh:
        return json.load(fh)
