#!/usr/bin/env bash
# Browser build in build/web. CanvasKit is served from our own host so the app
# works offline.
set -euo pipefail
cd "$(dirname "$0")/.."
"${FLUTTER:-$HOME/fvm/versions/stable/bin/flutter}" build web --release --no-web-resources-cdn
cd build/web
rm -f flutter_service_worker.js WASM_SOURCES.md

# The files the app needs offline: both CanvasKit builds Flutter may pick on
# this renderer, and none of the others.
mapfile -t files < <({
  find . -type f ! -path './canvaskit/*' ! -name sw.js ! -name vercel.json \
    ! -name index.html ! -name NOTICES ! -path './.*'
  ls ./canvaskit/canvaskit.{js,wasm} ./canvaskit/chromium/canvaskit.{js,wasm}
} | sed 's|^\./||' | sort)

build=$(cat index.html "${files[@]}" | sha256sum | cut -c1-16)
list="'./'$(printf ",'%s'" "${files[@]}")"
sed -i "s|__BUILD__|$build|; s|__FILES__|[$list]|" sw.js
echo "offline build $build: $((${#files[@]} + 1)) files"
