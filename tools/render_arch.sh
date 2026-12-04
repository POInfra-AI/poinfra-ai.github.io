#!/usr/bin/env bash
# Render the research-architecture figure from index.html into PNG images for the README.
# Usage: tools/render_arch.sh [chrome-binary]   (run from the repository root)
set -euo pipefail
CHROME="${1:-${CHROME:-google-chrome}}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PORT=8799
python3 -m http.server "$PORT" --directory "$ROOT" >/dev/null 2>&1 &
SRV=$!; trap 'kill $SRV' EXIT; sleep 1
for L in en zh; do
  "$CHROME" --headless --no-sandbox --hide-scrollbars --force-device-scale-factor=2 \
    --default-background-color=00000000 --virtual-time-budget=5000 --window-size=1160,900 \
    --screenshot="$ROOT/assets/architecture_$L.png" "http://localhost:$PORT/index.html?only=arch&lang=$L" >/dev/null 2>&1
  if command -v magick >/dev/null; then magick "$ROOT/assets/architecture_$L.png" -trim +repage "$ROOT/assets/architecture_$L.png"
  else convert "$ROOT/assets/architecture_$L.png" -trim +repage "$ROOT/assets/architecture_$L.png"; fi
done
echo "rendered assets/architecture_en.png and assets/architecture_zh.png"
