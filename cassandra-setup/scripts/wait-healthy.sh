#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
EXPECTED_UN="${1:-3}"
TIMEOUT_SEC="${2:-420}"
echo "Waiting for ${EXPECTED_UN} UN node(s) (timeout ${TIMEOUT_SEC}s)..."
deadline=$((SECONDS + TIMEOUT_SEC))
while (( SECONDS < deadline )); do
  if status="$(docker exec cassandra-1 nodetool status 2>/dev/null)"; then
    un="$(printf '%s\n' "$status" | grep -cE '^UN ' || true)"
    echo "  UN=${un}/${EXPECTED_UN}"
    if (( un >= EXPECTED_UN )); then
      echo "Cluster is ready."
      exit 0
    fi
  else
    echo "  cassandra-1 not ready yet..."
  fi
  sleep 8
done
echo "Timed out. Last nodetool status:"
docker exec cassandra-1 nodetool status || true
exit 1
