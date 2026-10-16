#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p data/node1 data/node2 data/node3
echo "Starting 3-node Cassandra lecture cluster (first boot 3-6 minutes)..."
docker compose up -d
"$ROOT/scripts/wait-healthy.sh"
echo
docker exec cassandra-1 nodetool status
echo
echo "Next: ./scripts/load-schema.sh"
