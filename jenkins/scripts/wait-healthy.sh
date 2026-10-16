#!/usr/bin/env bash
set -euo pipefail
TIMEOUT_SEC="${1:-180}"
echo "Waiting for Jenkins UI and seeded job (timeout ${TIMEOUT_SEC}s)..."
deadline=$((SECONDS + TIMEOUT_SEC))
while (( SECONDS < deadline )); do
  if curl -sf http://localhost:8082/login >/dev/null 2>&1 \
     && curl -sf -u admin:lecture http://localhost:8082/job/lecture-pipeline/api/json >/dev/null 2>&1; then
    echo "Jenkins is ready. Job lecture-pipeline exists."
    exit 0
  fi
  echo "  not ready (first boot installs plugins)..."
  sleep 5
done
echo "Timed out. docker logs jenkins --tail 50"
exit 1
