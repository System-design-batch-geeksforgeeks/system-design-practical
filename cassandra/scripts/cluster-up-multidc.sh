#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p data/node1 data/node2 data/node3 data/node4 data/node5
echo "Starting 5-node cluster (dc1=3, dc2=2)..."
docker compose -f docker-compose.yml -f docker-compose.multi-dc.yml up -d
"$ROOT/scripts/wait-healthy.sh" 5
docker exec cassandra-1 nodetool status
echo
echo "Then: docker exec -i cassandra-1 cqlsh < cql/02-nts-keyspace.cql"
