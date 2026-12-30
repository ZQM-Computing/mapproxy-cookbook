#!/usr/bin/env bash
set -Eeuo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
bash "$REPO_ROOT/scripts/mapproxy-smoke.sh" "$SCRIPT_DIR/mapproxy.yaml" demo_layer WMS WMTS
