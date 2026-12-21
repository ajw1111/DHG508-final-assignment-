#!/bin/bash
# Export the game for the web and prepare the Cloudflare Pages folder.
#
#   tools/build_pages.sh
#
# Result: godot/build/web (plain export) and godot/build/pages (deployable:
# gzipped wasm, worker, headers, patched index.html).
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$PWD"
GODOT="$HOME/Applications/Godot.app/Contents/MacOS/Godot"
[ -x "$GODOT" ] || GODOT="$(command -v godot || command -v godot4)"

WEB="$ROOT/godot/build/web"
PAGES="$ROOT/godot/build/pages"

echo "importing assets"
"$GODOT" --headless --path "$ROOT/godot" --import >/dev/null 2>&1 || true

echo "exporting $WEB"
rm -rf "$WEB"
mkdir -p "$WEB"
"$GODOT" --headless --path "$ROOT/godot" --export-release "Web" "$WEB/index.html" >/dev/null

echo "preparing $PAGES"
rm -rf "$PAGES"
cp -R "$WEB" "$PAGES"
gzip -9 -c "$PAGES/index.wasm" > "$PAGES/index.wasm.gz"
rm "$PAGES/index.wasm"
cp "$ROOT/tools/pages/_worker.js" "$PAGES/_worker.js"
cp "$ROOT/tools/pages/_headers" "$PAGES/_headers"
cp "$ROOT/tools/pages/voice.js" "$PAGES/voice.js"
python3 "$ROOT/tools/pages/patch_wasi.py" "$PAGES/index.html"

du -sh "$PAGES"
for f in "$PAGES"/*; do
  size=$(stat -f%z "$f")
  if [ "$size" -gt 26214400 ]; then
    echo "too large for Cloudflare (>25 MiB): $f"
    exit 1
  fi
done
echo "ok"
