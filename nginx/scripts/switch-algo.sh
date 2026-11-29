#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
ALGO="${1:?usage: switch-algo.sh roundrobin|weighted|leastconn|iphash|hash|random|backup|split|stream}"
SRC="$ROOT/config/algos/${ALGO}.conf"
if [[ ! -f "$SRC" ]]; then
  echo "unknown algo: $ALGO"
  echo "known: roundrobin weighted leastconn iphash hash random backup split stream"
  exit 1
fi
if docker exec nginx-lb nginx -v 2>&1 | grep -qi openresty; then
  echo "OpenResty stack is up. Custom Lua is in config/openresty.conf — not switch-algo."
  echo "For OSS algorithms: ./scripts/cluster-up.sh"
  exit 1
fi
cp "$SRC" "$ROOT/config/nginx.conf"
if ! docker exec nginx-lb nginx -t; then
  echo "nginx -t failed; restoring roundrobin"
  cp "$ROOT/config/algos/roundrobin.conf" "$ROOT/config/nginx.conf"
  docker exec nginx-lb nginx -t
  exit 1
fi
docker exec nginx-lb nginx -s reload
echo "Reloaded: $ALGO"
echo "Hit: ./scripts/hit.sh    Browser: http://localhost:18080/demo/"
if [[ "$ALGO" == "stream" ]]; then
  echo "L4 also on http://localhost:18090/  (TCP proxy, still HTTP payload)"
fi
