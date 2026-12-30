#!/usr/bin/env bash
# Shared fail-closed MapProxy config smoke test. Does not seed or fetch tiles.
set -Eeuo pipefail

if [[ $# -lt 3 ]]; then
  echo "usage: mapproxy-smoke.sh CONFIG EXPECTED_LAYER WMS [WMTS ...]" >&2
  exit 2
fi
CONFIG_FILE="$1"
EXPECTED_LAYER="$2"
shift 2
PROTOCOLS=("$@")
MAPPROXY_UTIL="${MAPPROXY_UTIL:-mapproxy-util}"
PORT="${PORT:-8084}"
BASE_URL="http://127.0.0.1:$PORT"
TMP_DIR="$(mktemp -d)"
SERVER_PID=""

cleanup() {
  local status=$?
  if [[ -n "$SERVER_PID" ]]; then
    kill "$SERVER_PID" 2>/dev/null || true
    wait "$SERVER_PID" 2>/dev/null || true
  fi
  if (( status != 0 )) && [[ -s "$TMP_DIR/server.log" ]]; then
    echo "MapProxy server log:" >&2
    cat "$TMP_DIR/server.log" >&2
  fi
  rm -rf "$TMP_DIR"
  exit "$status"
}
trap cleanup EXIT

command -v "$MAPPROXY_UTIL" >/dev/null 2>&1 || { echo "MapProxy utility not found: $MAPPROXY_UTIL" >&2; exit 127; }
command -v curl >/dev/null 2>&1 || { echo "curl is required for the local HTTP checks" >&2; exit 127; }
[[ -s "$CONFIG_FILE" ]] || { echo "MapProxy configuration not found or empty: $CONFIG_FILE" >&2; exit 2; }
[[ "$PORT" =~ ^[0-9]+$ ]] && (( PORT >= 1 && PORT <= 65535 )) || { echo "PORT must be an integer from 1 through 65535" >&2; exit 2; }

"$MAPPROXY_UTIL" serve-develop -b "127.0.0.1:$PORT" "$CONFIG_FILE" >"$TMP_DIR/server.log" 2>&1 &
SERVER_PID=$!

ready=0
for _ in $(seq 1 30); do
  if curl --fail --silent --show-error --max-time 2 "$BASE_URL/" -o /dev/null 2>/dev/null; then
    ready=1
    break
  fi
  if ! kill -0 "$SERVER_PID" 2>/dev/null; then
    echo "MapProxy exited before becoming ready." >&2
    exit 1
  fi
  sleep 1
done
if [[ "$ready" != "1" ]]; then echo "MapProxy did not become ready at $BASE_URL within 30 seconds." >&2; exit 1; fi

for protocol in "${PROTOCOLS[@]}"; do
  case "$protocol" in WMS|WMTS) ;; *) echo "Unsupported capabilities protocol: $protocol" >&2; exit 2 ;; esac
  response="$TMP_DIR/${protocol,,}-capabilities.xml"
  url="$BASE_URL/service?SERVICE=$protocol&REQUEST=GetCapabilities"
  curl --fail --silent --show-error --max-time 10 "$url" -o "$response"
  if ! grep -Fq "$EXPECTED_LAYER" "$response"; then
    echo "$protocol capabilities did not contain expected layer '$EXPECTED_LAYER'." >&2
    exit 1
  fi
  echo "$protocol capabilities contain expected layer: $EXPECTED_LAYER"
done
echo "MapProxy config smoke check passed; listener was loopback-only."
