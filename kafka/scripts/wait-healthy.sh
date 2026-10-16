#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib-kafka.sh
source "$ROOT/scripts/lib-kafka.sh"
TIMEOUT_SEC="${1:-120}"
echo "Waiting for Kafka bootstrap kafka-1:9092 (timeout ${TIMEOUT_SEC}s)..."
deadline=$((SECONDS + TIMEOUT_SEC))
while (( SECONDS < deadline )); do
  if kafka_topics --list >/dev/null 2>&1; then
    echo "Brokers are accepting metadata requests."
    exit 0
  fi
  echo "  not ready yet..."
  sleep 5
done
echo "Timed out. Logs:"
docker logs kafka-1 --tail 40 || true
exit 1
