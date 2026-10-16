#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p data/keeper-{1,2,3} data/ch-01 data/ch-02
echo "Starting ClickHouse Keeper (3) + 1 shard x 2 replicas..."
docker compose up -d keeper-1 keeper-2 keeper-3
sleep 3
docker compose up -d ch-01 ch-02
"$ROOT/scripts/wait-healthy.sh"
echo
"$ROOT/scripts/cluster-status.sh"
echo
echo "Next: ./scripts/load-schema.sh"
