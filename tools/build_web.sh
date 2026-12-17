#!/bin/bash
# Build the web version into build/web.
#   LIFF_ID=1234567890-AbcdEfgh tools/build_web.sh
# Without LIFF_ID the build contains no LINE features.
set -euo pipefail
cd "$(dirname "$0")/.."

python=.venv/bin/python
[ -x "$python" ] || python=python3
"$python" tools/subset_fonts.py # fails if a displayed character is missing

(cd tools/liff && npm ci --ignore-scripts --no-fund --no-audit && npm run check && npm run build)

# Content hashes in file names make long caching safe. See
# web/staticwebapp.config.json for the matching headers.
flutter build web --release --web-content-hash --dart-define=LIFF_ID="${LIFF_ID:-}"

# CanvasKit comes from Google's CDN (Flutter's default), so these copies and
# the symbol files are never requested.
rm -rf build/web/canvaskit
find build/web -name '*.symbols' -delete
