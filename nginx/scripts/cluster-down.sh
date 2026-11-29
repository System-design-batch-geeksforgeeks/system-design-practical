#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
docker compose --profile client --profile java down 2>/dev/null || true
docker compose down 2>/dev/null || true
docker compose -f docker-compose.openresty.yml --profile client --profile java down 2>/dev/null || true
docker compose -f docker-compose.openresty.yml down 2>/dev/null || true
echo "Stopped. Wipe: ./scripts/reset-cluster.sh"
