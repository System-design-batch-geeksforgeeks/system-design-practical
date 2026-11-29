#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "OpenResty stack is exclusive (same host ports). Stopping it if present..."
docker compose -f docker-compose.openresty.yml --profile client --profile java down 2>/dev/null || true
docker compose -f docker-compose.openresty.yml down 2>/dev/null || true
cp "$ROOT/config/algos/roundrobin.conf" "$ROOT/config/nginx.conf"
echo "Starting Nginx OSS + 3 backends (round_robin)..."
docker compose up -d --build app-1 app-2 app-3 nginx
"$ROOT/scripts/wait-healthy.sh"
echo
"$ROOT/scripts/cluster-status.sh"
echo
echo "Browser: http://localhost:18080/demo/"
echo "Switch algorithm: ./scripts/switch-algo.sh weighted"
