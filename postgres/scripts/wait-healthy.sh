#!/usr/bin/env bash
set -euo pipefail
TIMEOUT_SEC="${1:-120}"
echo "Waiting for Postgres (timeout ${TIMEOUT_SEC}s)..."
deadline=$((SECONDS + TIMEOUT_SEC))
while (( SECONDS < deadline )); do
  if docker exec pg-coordinator pg_isready -U lecture -d lecture >/dev/null 2>&1; then
    w=0
    docker exec pg-worker-1 pg_isready -U lecture -d lecture >/dev/null 2>&1 && w=$((w + 1))
    docker exec pg-worker-2 pg_isready -U lecture -d lecture >/dev/null 2>&1 && w=$((w + 1))
    echo "  citus coordinator up, workers ready=${w}/2"
    if (( w >= 2 )); then
      echo "Citus is ready."
      exit 0
    fi
  elif docker exec pg-primary pg_isready -U lecture -d lecture >/dev/null 2>&1; then
    r=0
    docker exec pg-replica-1 pg_isready -U lecture -d lecture >/dev/null 2>&1 && r=$((r + 1))
    docker exec pg-replica-2 pg_isready -U lecture -d lecture >/dev/null 2>&1 && r=$((r + 1))
    echo "  primary up, replicas ready=${r}/2"
    if (( r >= 2 )); then
      echo "Streaming replica stack is ready."
      exit 0
    fi
  else
    echo "  no postgres yet"
  fi
  sleep 3
done
echo "Timed out. docker ps -a ; docker logs pg-primary --tail 40"
exit 1
