# -*- coding: utf-8 -*-
"""The deploy contract with Cloudflare Pages.

Cloudflare refuses any file over 25 MiB, so the 34 MB wasm is stored gzipped
and unpacked in the browser.  These tests keep that arrangement honest: if a
build ever ships the raw wasm again, or the shim goes missing, the deploy is
wrong even though the game would run locally.
"""

import os

import pytest

LIMIT = 25 * 1024 * 1024


@pytest.fixture(scope="module")
def pages(root):
    path = os.path.join(root, "godot", "build", "pages")
    if not os.path.isdir(path):
        pytest.skip("run tools/build_pages.sh first")
    return path


def _files(pages):
    return [os.path.join(pages, name) for name in sorted(os.listdir(pages)) if os.path.isfile(os.path.join(pages, name))]


def test_no_file_exceeds_the_cloudflare_limit(pages):
    for path in _files(pages):
        size = os.path.getsize(path)
        assert size <= LIMIT, f"{os.path.basename(path)} is {size/1e6:.1f} MB, over the 25 MiB cap"


def test_the_wasm_is_stored_gzipped(pages):
    assert not os.path.exists(os.path.join(pages, "index.wasm")), (
        "the raw 34 MB wasm must not be in the deploy folder"
    )
    gz = os.path.join(pages, "index.wasm.gz")
    assert os.path.exists(gz)
    with open(gz, "rb") as fh:
        magic = fh.read(2)
    assert magic == b"\x1f\x8b", "index.wasm.gz is not a gzip file"
    assert os.path.getsize(gz) > 4 * 1024 * 1024, "the gzipped wasm looks like a stub"


def test_the_page_unpacks_the_wasm_itself(pages):
    html = open(os.path.join(pages, "index.html"), encoding="utf-8").read()
    assert html.count("DecompressionStream") == 1, (
        "the index.html shim must appear exactly once"
    )
    assert "index\\.wasm" in html or "index.wasm" in html
    assert 'src="index.js"' in html


def test_the_worker_serves_the_wasm_at_its_real_name(pages):
    worker = open(os.path.join(pages, "_worker.js"), encoding="utf-8").read()
    assert "/index.wasm.gz" in worker
    assert "application/wasm" in worker
    assert "env.ASSETS.fetch" in worker


def test_headers_cache_the_heavy_files(pages):
    headers = open(os.path.join(pages, "_headers"), encoding="utf-8").read()
    assert "/index.wasm.gz" in headers
    assert "immutable" in headers
    assert "no-cache" in headers, "index.html must not be cached, or players keep the old build"


def test_the_pack_carries_the_story(pages, nodes):
    pck = os.path.join(pages, "index.pck")
    assert os.path.exists(pck)
    assert os.path.getsize(pck) > 15 * 1024 * 1024, "the pck is too small to hold the plates and the font"
    # the story itself lives in the project data, not in the pck listing; at
    # least prove the build was made from a full data set
    assert len(nodes) == 29
