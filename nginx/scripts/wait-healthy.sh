#!/usr/bin/env bash
set -euo pipefail
TIMEOUT_SEC="${1:-90}"
echo "Waiting for Nginx + 3 backends (timeout ${TIMEOUT_SEC}s)..."
deadline=$((SECONDS + TIMEOUT_SEC))
while (( SECONDS < deadline )); do
  ok=0
  for n in nginx-app-1 nginx-app-2 nginx-app-3; do
    if docker exec "$n" python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health')" >/dev/null 2>&1; then
      ok=$((ok + 1))
    fi
  done
  lb=0
  if docker exec nginx-lb wget -qO- http://127.0.0.1/nginx-health >/dev/null 2>&1 \
    || curl -sf http://localhost:18080/nginx-health >/dev/null 2>&1; then
    lb=1
  fi
  echo "  backends=${ok}/3 nginx=${lb}"
  if (( ok >= 3 && lb == 1 )); then
    echo "Nginx lecture stack is ready."
    exit 0
  fi
  sleep 2
done
echo "Timed out. docker logs nginx-lb --tail 40"
exit 1
