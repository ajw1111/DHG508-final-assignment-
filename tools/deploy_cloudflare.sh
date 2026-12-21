#!/bin/bash
# Build The Blue Vase for the web and put it on Cloudflare Pages.
#
#   tools/deploy_cloudflare.sh [project-name]
#
# Needs: Godot 4.3 with the web export templates, node/npx, and a wrangler
# login (`npx wrangler login`, once).
set -euo pipefail

cd "$(dirname "$0")/.."
ROOT="$PWD"
PROJECT="${1:-blue-vase}"
DEPLOY="$ROOT/godot/build/pages"

echo "1/2  building the Pages folder"
"$ROOT/tools/build_pages.sh"

echo "2/2  deploying to Cloudflare Pages as '$PROJECT'"
cd "$ROOT"
npx --yes wrangler@latest pages deploy "$DEPLOY" --project-name "$PROJECT" --commit-dirty=true

echo
echo "done — https://$PROJECT.pages.dev"
