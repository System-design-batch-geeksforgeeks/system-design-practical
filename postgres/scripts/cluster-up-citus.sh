#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "Citus cannot share the streaming-replica stack (ports 15432–15434). Stopping it..."
docker compose --profile client --profile java down 2>/dev/null || true
docker compose down 2>/dev/null || true
mkdir -p data/citus-coordinator data/citus-worker-1 data/citus-worker-2
echo "Starting Citus coordinator + 2 workers..."
docker compose -f docker-compose.citus.yml up -d pg-coordinator pg-worker-1 pg-worker-2
"$ROOT/scripts/wait-healthy.sh" 180
echo
"$ROOT/scripts/cluster-status.sh"
echo
echo "Next: ./scripts/load-schema.sh   (registers workers + distributed tables)"
