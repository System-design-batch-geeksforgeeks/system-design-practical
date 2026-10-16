#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p data/redis-1 data/redis-2 data/redis-3
echo "Starting Redis primary + replicas + 3 Sentinels..."
docker compose -f docker-compose.yml -f docker-compose.sentinel.yml up -d
"$ROOT/scripts/wait-healthy.sh"
echo "Waiting for Sentinel quorum..."
for i in 1 2 3 4 5 6 7 8 9 10; do
  if docker exec sentinel-1 redis-cli -p 26379 SENTINEL master lecture-primary >/dev/null 2>&1; then
    echo "Sentinels are watching lecture-primary."
    docker exec sentinel-1 redis-cli -p 26379 SENTINEL get-master-addr-by-name lecture-primary
    echo "Next: stop redis-1 to watch failover (see docs/03-sentinel-failover.md)"
    exit 0
  fi
  sleep 2
done
echo "Sentinel not ready yet. Check: docker logs sentinel-1"
exit 1
