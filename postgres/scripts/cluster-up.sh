#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p data/pg-primary data/pg-replica-1 data/pg-replica-2
echo "Citus stack is exclusive (same host ports). Stopping it if present..."
docker compose -f docker-compose.citus.yml --profile client --profile java down 2>/dev/null || true
docker compose -f docker-compose.citus.yml down 2>/dev/null || true
echo "Starting Postgres primary + 2 hot standbys..."
docker compose up -d pg-primary pg-replica-1 pg-replica-2
"$ROOT/scripts/wait-healthy.sh"
echo
"$ROOT/scripts/cluster-status.sh"
echo
echo "Next: ./scripts/load-schema.sh"
