#!/usr/bin/env bash
set -euo pipefail

: "${CAPTURE_URL:?Set CAPTURE_URL}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR}"

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"

cd "$PROJECT_DIR"
/usr/bin/time -p mkdir -p "$CAPTURE_DIR"

export CAPTURE_URL CAPTURE_DIR
export CAPTURE_AUTO_START="true"
export CAPTURE_START_SELECTOR="#start"
export CAPTURE_READY_SELECTOR="canvas#game"
export CAPTURE_STRICT="0"

if /usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"; then
  if [[ -s "$CAPTURE_DIR/final-desktop.png" && -s "$CAPTURE_DIR/final-mobile.png" ]]; then
    exit 0
  fi
  echo "Capture script completed without both final PNG files" >&2
  exit 1
else
  status=$?
  if [[ $status -eq 75 ]]; then
    exit 75
  fi
  exit 1
fi
