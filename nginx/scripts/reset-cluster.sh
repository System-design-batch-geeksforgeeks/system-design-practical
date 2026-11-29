#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
"$ROOT/scripts/cluster-down.sh"
cp "$ROOT/config/algos/roundrobin.conf" "$ROOT/config/nginx.conf"
echo "Stopped and restored roundrobin.conf. Start with ./scripts/cluster-up.sh"
