#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "=== docker compose ==="
docker compose ps 2>/dev/null || true
docker compose -f docker-compose.cluster.yml ps 2>/dev/null || true
echo
if docker exec redis-1 redis-cli ping >/dev/null 2>&1; then
  echo "=== replication ==="
  docker exec redis-1 redis-cli INFO replication
  echo
  echo "=== persistence ==="
  docker exec redis-1 redis-cli INFO persistence | grep -E 'aof_enabled|rdb_last|aof_last'
fi
if docker exec sentinel-1 redis-cli -p 26379 ping >/dev/null 2>&1; then
  echo
  echo "=== sentinel master ==="
  docker exec sentinel-1 redis-cli -p 26379 SENTINEL get-master-addr-by-name lecture-primary
fi
if docker exec redis-c1 redis-cli ping >/dev/null 2>&1; then
  echo
  echo "=== cluster nodes ==="
  docker exec redis-c1 redis-cli cluster nodes
  echo
  echo "=== cluster slots (sample) ==="
  docker exec redis-c1 redis-cli cluster slots | head -40
fi
