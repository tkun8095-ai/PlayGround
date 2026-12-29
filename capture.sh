#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
: "${CAPTURE_URL:?Set CAPTURE_URL to the exact preview URL.}"
: "${CAPTURE_DIR:?Set CAPTURE_DIR to an evidence directory outside the project.}"
RUNTIME_DIR="${RUNTIME_DIR:-/home/runner/work/_temp/omgithub-runtime}"

case "$CAPTURE_URL" in
  http://*|https://*) ;;
  *) echo 'CAPTURE_URL must be an absolute HTTP(S) URL.' >&2; exit 1 ;;
esac
case "$(cd "$(dirname "$CAPTURE_DIR")" 2>/dev/null && pwd)/$(basename "$CAPTURE_DIR")/" in
  "$PROJECT_DIR/"|"$PROJECT_DIR/"*) echo 'CAPTURE_DIR must be outside the source project.' >&2; exit 1 ;;
esac

/usr/bin/time -p mkdir -p "$CAPTURE_DIR"
/usr/bin/time -p test -f "$RUNTIME_DIR/scripts/default-capture.mjs"
# The runtime capture opens CAPTURE_URL verbatim, waits for loaded content, saves
# final-desktop.png and final-mobile.png, and closes only the browser it launched.
export CAPTURE_STRICT=1
export CAPTURE_READY_SELECTOR="${CAPTURE_READY_SELECTOR:-#game}"
exec /usr/bin/time -p node "$RUNTIME_DIR/scripts/default-capture.mjs"
