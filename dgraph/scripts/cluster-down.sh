#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
docker compose --profile client down 2>/dev/null || true
docker compose down
echo "Stopped. Data kept. Wipe: ./scripts/reset-cluster.sh"
