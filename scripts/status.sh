#!/usr/bin/env bash
# Quick health check: Tailscale peers, camera still, optional OpenClaw gateway.
# Usage: ./scripts/status.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1091
  source "$ROOT/.env"
  set +a
fi

ok() { printf "  [ok]   %s\n" "$1"; }
bad() { printf "  [fail] %s\n" "$1"; }
info() { printf "  [--]   %s\n" "$1"; }

echo "== NEXUS status $(date -Iseconds) =="

echo
echo "Tailscale"
if command -v tailscale >/dev/null 2>&1; then
  if tailscale status >/dev/null 2>&1; then
    ok "tailscale is up"
    # Hide emails / login names; keep hostname + os + status columns.
    tailscale status --peers 2>/dev/null | awk '{
      # typical: IP  HOSTNAME  USER  OS  STATUS
      printf "         %-16s %-18s %s %s\n", $1, $2, $(NF-1), $NF
    }' || tailscale status | awk '{print "         "$1, $2, $NF}'
  else
    bad "tailscale is installed but not running (try: tailscale up)"
  fi
else
  info "tailscale CLI not found — LAN-only is fine"
fi

echo
echo "IP Webcam"
CAM_BASE="${NARZO_CAM_BASE:-http://narzo:8080}"
CAM_URL="${NARZO_CAM_URL:-$CAM_BASE/shot.jpg}"
curl_flags=(-fsSL --max-time 8 -o /dev/null)
if [[ "${NARZO_INSECURE_TLS:-1}" == "1" ]]; then
  curl_flags+=(-k)
fi
if curl "${curl_flags[@]}" "$CAM_URL"; then
  ok "snapshot reachable: $CAM_URL"
else
  bad "snapshot not reachable: $CAM_URL"
fi

echo
echo "OpenClaw gateway"
GW="${OPENCLAW_GATEWAY:-http://127.0.0.1:18789}"
if curl -fsSL --max-time 5 -o /dev/null "$GW" 2>/dev/null; then
  ok "gateway answered: $GW"
else
  info "gateway not answering on $GW (start OpenClaw on the MacBook)"
fi

echo
echo "Captures"
OUTDIR="${NEXUS_CAPTURE_DIR:-$ROOT/captures}"
if [[ -d "$OUTDIR" ]]; then
  count="$(find "$OUTDIR" -type f -name '*.jpg' 2>/dev/null | wc -l | tr -d ' ')"
  latest="$(ls -1t "$OUTDIR"/*.jpg 2>/dev/null | head -1 || true)"
  ok "$count jpg in $OUTDIR"
  if [[ -n "${latest:-}" ]]; then
    info "latest: $latest"
  fi
else
  info "no captures dir yet (run scripts/snapshot.sh)"
fi
