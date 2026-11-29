#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "Custom Lua balancer cannot share the OSS Nginx container (same ports). Stopping it..."
docker compose --profile client --profile java down 2>/dev/null || true
docker compose down 2>/dev/null || true
echo "Starting OpenResty + 3 backends (balancer_by_lua X-User-Id % 3)..."
docker compose -f docker-compose.openresty.yml up -d --build app-1 app-2 app-3 nginx
"$ROOT/scripts/wait-healthy.sh"
echo
"$ROOT/scripts/cluster-status.sh"
echo
echo "Try: curl -s -H 'X-User-Id: 1' http://localhost:18080/  (always app-2; 0→app-1, 2→app-3)"
echo "Client: ./scripts/run-client.sh custom"
