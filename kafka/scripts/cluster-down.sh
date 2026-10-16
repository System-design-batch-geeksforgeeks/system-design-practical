#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
docker compose -f docker-compose.kraft.yml --profile ui --profile client --profile java down 2>/dev/null || true
docker compose -f docker-compose.zookeeper.yml --profile ui --profile client --profile java down 2>/dev/null || true
echo "Stopped. Data kept under ./data. Wipe with: ./scripts/reset-cluster.sh"
