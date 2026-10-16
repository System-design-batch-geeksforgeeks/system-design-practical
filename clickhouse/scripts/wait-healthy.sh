#!/usr/bin/env bash
set -euo pipefail
EXPECTED="${1:-2}"
TIMEOUT_SEC="${2:-120}"
echo "Waiting for ${EXPECTED} ClickHouse replica(s) to answer SELECT 1 (timeout ${TIMEOUT_SEC}s)..."
deadline=$((SECONDS + TIMEOUT_SEC))
nodes=(ch-01 ch-02 ch-03 ch-04)
while (( SECONDS < deadline )); do
  ok=0
  for n in "${nodes[@]}"; do
    if docker exec "$n" clickhouse-client --query 'SELECT 1' >/dev/null 2>&1; then
      ok=$((ok + 1))
    fi
  done
  echo "  ready=${ok}/${EXPECTED}"
  if (( ok >= EXPECTED )); then
    echo "ClickHouse is ready."
    exit 0
  fi
  sleep 4
done
echo "Timed out. docker logs ch-01 --tail 40"
exit 1
