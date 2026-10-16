#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p data/redis-1 data/redis-2 data/redis-3
echo "Starting Redis primary + 2 replicas..."
docker compose up -d redis-1 redis-2 redis-3
"$ROOT/scripts/wait-healthy.sh"
echo
docker exec redis-1 redis-cli INFO replication | grep -E 'role|connected_slaves|master_host|master_link'
echo
echo "Next: ./scripts/load-data.sh"
