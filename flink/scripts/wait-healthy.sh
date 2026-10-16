#!/usr/bin/env bash
set -euo pipefail
TIMEOUT_SEC="${1:-90}"
echo "Waiting for Flink REST on jobmanager:8081 (timeout ${TIMEOUT_SEC}s)..."
deadline=$((SECONDS + TIMEOUT_SEC))
while (( SECONDS < deadline )); do
  if docker exec flink-jobmanager bash -c 'exec 3<>/dev/tcp/127.0.0.1/8081' 2>/dev/null; then
    echo "JobManager REST is up."
    exit 0
  fi
  echo "  not ready..."
  sleep 3
done
echo "Timed out. docker logs flink-jobmanager --tail 40"
exit 1
