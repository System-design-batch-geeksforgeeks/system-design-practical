#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
"$ROOT/scripts/cluster-down.sh"
rm -rf "$ROOT/data"
echo "Wiped. Start again with: ./scripts/cluster-up.sh"
