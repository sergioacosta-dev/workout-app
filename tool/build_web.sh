#!/usr/bin/env bash
# Browser build in build/web. CanvasKit is served from our own host so the app
# works offline and calls nobody else.
set -euo pipefail
cd "$(dirname "$0")/.."
"${FLUTTER:-$HOME/fvm/versions/stable/bin/flutter}" build web --release --no-web-resources-cdn
rm -f build/web/flutter_service_worker.js build/web/WASM_SOURCES.md
