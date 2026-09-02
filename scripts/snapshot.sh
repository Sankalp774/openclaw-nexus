#!/usr/bin/env bash
# Grab one still from IP Webcam and save it under captures/.
# Usage: ./scripts/snapshot.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi

URL="${NARZO_CAM_URL:-${NARZO_CAM_BASE:-http://narzo:8080}/shot.jpg}"
OUTDIR="${NEXUS_CAPTURE_DIR:-$ROOT/captures}"
mkdir -p "$OUTDIR"

stamp="$(date +%Y-%m-%d_%H-%M)"
dest="$OUTDIR/${stamp}.jpg"

curl_flags=(-fsSL --max-time 15)
if [[ "${NARZO_INSECURE_TLS:-1}" == "1" ]]; then
  curl_flags+=(-k)
fi

if ! curl "${curl_flags[@]}" "$URL" -o "$dest"; then
  echo "snapshot failed: could not fetch $URL" >&2
  exit 1
fi

if [[ ! -s "$dest" ]]; then
  echo "snapshot failed: empty file from $URL" >&2
  rm -f "$dest"
  exit 1
fi

echo "$dest"
