#!/usr/bin/env bash
# Lists seed tasks and performs a dry run only. Never fetches tiles.
set -Eeuo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MAPPROXY_SEED="${MAPPROXY_SEED:-mapproxy-seed}"
CONFIG_FILE="$SCRIPT_DIR/mapproxy.yaml"
SEED_FILE="$SCRIPT_DIR/seed.yaml"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

command -v "$MAPPROXY_SEED" >/dev/null 2>&1 || {
  echo "MapProxy seed utility not found: $MAPPROXY_SEED" >&2
  exit 127
}
[[ -s "$CONFIG_FILE" ]] || {
  echo "Copy a reviewed MapProxy config to $CONFIG_FILE before running." >&2
  exit 2
}
[[ -s "$SEED_FILE" ]] || {
  echo "Seed configuration not found: $SEED_FILE" >&2
  exit 2
}

echo "--- seed summary (no tile requests) ---"
"$MAPPROXY_SEED" -f "$CONFIG_FILE" -s "$SEED_FILE" --summary

echo "--- dry run (first 10 lines; no tile requests) ---"
"$MAPPROXY_SEED" -f "$CONFIG_FILE" -s "$SEED_FILE" --dry-run >"$TMP_DIR/dry-run.log" 2>&1
sed -n '1,10p' "$TMP_DIR/dry-run.log"
echo "MapProxy seed dry-run completed; no tiles were fetched."
