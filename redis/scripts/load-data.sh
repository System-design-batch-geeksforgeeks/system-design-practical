#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "Loading seed/00-load.redis into redis-1 (primary)..."
docker exec -i redis-1 redis-cli < "$ROOT/seed/00-load.redis"
echo "Verify on a replica (read):"
docker exec redis-2 redis-cli GET user:alice
echo "Done."
