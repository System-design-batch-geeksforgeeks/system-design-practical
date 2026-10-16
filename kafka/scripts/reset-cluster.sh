#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
"$ROOT/scripts/cluster-down.sh"
rm -rf "$ROOT/data"
echo "Wiped. Start with ./scripts/cluster-up-kraft.sh or ./scripts/cluster-up-zookeeper.sh"
