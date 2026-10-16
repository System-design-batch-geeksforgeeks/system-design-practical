#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
docker compose -f docker-compose.yml -f docker-compose.multi-dc.yml down 2>/dev/null || true
docker compose down
echo "Stopped. Data kept under ./data. Wipe with: ./scripts/reset-cluster.sh"
