#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
docker compose --profile client down 2>/dev/null || true
docker compose down 2>/dev/null || true
docker compose -f docker-compose.sharded.yml --profile client down 2>/dev/null || true
docker compose -f docker-compose.sharded.yml down 2>/dev/null || true
echo "Stopped. Data kept under ./data. Wipe: ./scripts/reset-cluster.sh"
