#!/usr/bin/env bash
set -euo pipefail
TIMEOUT_SEC="${1:-120}"
echo "Waiting for Alpha HTTP /health (timeout ${TIMEOUT_SEC}s)..."
deadline=$((SECONDS + TIMEOUT_SEC))
while (( SECONDS < deadline )); do
  if docker run --rm --network lecture-dgraph curlimages/curl:8.5.0 \
      curl -sf http://alpha1:8080/health >/dev/null 2>&1; then
    echo "Alpha1 is healthy."
    exit 0
  fi
  echo "  not ready..."
  sleep 4
done
echo "Timed out. docker logs dgraph-alpha1 --tail 40"
exit 1
