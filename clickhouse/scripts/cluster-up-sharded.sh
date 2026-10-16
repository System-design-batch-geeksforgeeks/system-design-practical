#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "Sharded stack is exclusive (same ports as the 1-shard compose). Stopping the other stack..."
docker compose --profile client down 2>/dev/null || true
docker compose down 2>/dev/null || true
mkdir -p data/keeper-{1,2,3} data/ch-{01,02,03,04}
echo "Starting 2 shards x 2 replicas + Keeper..."
docker compose -f docker-compose.sharded.yml up -d
"$ROOT/scripts/wait-healthy.sh" 4 180
echo
"$ROOT/scripts/cluster-status.sh"
echo
echo "Re-run ./scripts/load-schema.sh so ON CLUSTER DDL reaches shard 2."
