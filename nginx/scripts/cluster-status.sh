#!/usr/bin/env bash
set -euo pipefail
echo "=== compose ==="
docker compose ps 2>/dev/null || true
docker compose -f docker-compose.openresty.yml ps 2>/dev/null || true
echo
echo "=== nginx -v ==="
docker exec nginx-lb nginx -v 2>&1 || true
echo
echo "=== upstream servers in running config ==="
docker exec nginx-lb nginx -T 2>/dev/null | grep -E 'least_conn|ip_hash|hash |random|weight=|backup|balancer_by_lua|server app-' | head -40 || true
echo
echo "=== sample hit ==="
curl -sf http://localhost:18080/ && echo
echo "Direct backends: :18081 :18082 :18083  (bypass the LB)"
echo "Demo UI: http://localhost:18080/demo/"
