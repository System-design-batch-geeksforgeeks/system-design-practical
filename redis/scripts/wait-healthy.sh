#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
EXPECTED="${1:-3}"
TIMEOUT_SEC="${2:-90}"
echo "Waiting for ${EXPECTED} Redis node(s) to PONG (timeout ${TIMEOUT_SEC}s)..."
deadline=$((SECONDS + TIMEOUT_SEC))
nodes=(redis-1 redis-2 redis-3)
while (( SECONDS < deadline )); do
  ok=0
  for n in "${nodes[@]}"; do
    if docker exec "$n" redis-cli ping 2>/dev/null | grep -q PONG; then
      ok=$((ok + 1))
    fi
  done
  echo "  PONG=${ok}/${EXPECTED}"
  if (( ok >= EXPECTED )); then
    echo "Replica stack is ready."
    exit 0
  fi
  sleep 3
done
echo "Timed out."
docker compose ps || true
exit 1
