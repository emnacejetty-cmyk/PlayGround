#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="$PROJECT_DIR/dist"
PORT="${PORT:-3000}"
METADATA_DIR="${OPENCODE_WEB_DIR:-/home/runner/work/_temp/omgithub-web}"

cd "$PROJECT_DIR"

/usr/bin/time -p mkdir -p "$DIST_DIR"
/usr/bin/time -p rm -rf "$DIST_DIR"
/usr/bin/time -p mkdir -p "$DIST_DIR"
/usr/bin/time -p cp "$PROJECT_DIR/index.html" "$DIST_DIR/index.html"

mkdir -p "$METADATA_DIR"
/usr/bin/time -p bash -c 'cat > "$1/deployment-output.json" <<EOF
{"project":"$2","directory":"$3"}
EOF' _ "$METADATA_DIR" "$PROJECT_DIR" "$DIST_DIR"

if [[ -f package.json ]]; then
  /usr/bin/time -p npm install
  if node -e 'const p=require("./package.json"); process.exit(p.scripts?.build ? 0 : 1)' 2>/dev/null; then
    /usr/bin/time -p npm run build
  fi
fi

if [[ ! -f "$DIST_DIR/index.html" ]]; then
  echo "Built static output missing dist/index.html" >&2
  exit 1
fi

exec /usr/bin/time -p python3 -m http.server "$PORT" --directory "$DIST_DIR" --bind 0.0.0.0
