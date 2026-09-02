#!/usr/bin/env bash
# Take a snapshot every CAPTURE_INTERVAL_SEC seconds (default 300 = 5 minutes).
# Usage: ./scripts/capture-loop.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi

INTERVAL="${CAPTURE_INTERVAL_SEC:-300}"
echo "capture-loop: every ${INTERVAL}s  (Ctrl-C to stop)"

while true; do
  if "$ROOT/scripts/snapshot.sh"; then
    :
  else
    echo "capture-loop: snapshot failed at $(date -Iseconds)" >&2
  fi
  sleep "$INTERVAL"
done
