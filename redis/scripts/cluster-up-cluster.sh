#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "Redis Cluster cannot share the replica stack. Stopping other Redis compose projects..."
docker compose -f docker-compose.yml -f docker-compose.sentinel.yml down 2>/dev/null || true
docker compose down 2>/dev/null || true
mkdir -p data/cluster/c{1,2,3,4,5,6}
echo "Starting 6 Redis Cluster nodes (3 primaries + 3 replicas)..."
docker compose -f docker-compose.cluster.yml up -d redis-c1 redis-c2 redis-c3 redis-c4 redis-c5 redis-c6
echo "Waiting for nodes to accept connections..."
for n in redis-c1 redis-c2 redis-c3 redis-c4 redis-c5 redis-c6; do
  for i in $(seq 1 30); do
    if docker exec "$n" redis-cli ping >/dev/null 2>&1; then
      break
    fi
    sleep 1
  done
done
echo "Forming cluster (first boot only; later boots reuse nodes.conf)..."
if docker exec redis-c1 redis-cli cluster info 2>/dev/null | grep -q 'cluster_state:ok'; then
  echo "Cluster already formed."
else
  docker exec redis-c1 redis-cli --cluster create \
    redis-c1:6379 redis-c2:6379 redis-c3:6379 \
    redis-c4:6379 redis-c5:6379 redis-c6:6379 \
    --cluster-replicas 1 --cluster-yes
fi
docker exec redis-c1 redis-cli cluster nodes
echo
echo "Next: ./scripts/run-client.sh cluster"
