#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib-kafka.sh
source "$ROOT/scripts/lib-kafka.sh"
echo "Creating topic lecture-events (6 partitions, RF=3) if missing..."
if kafka_topics --list | grep -qx lecture-events; then
  echo "already exists"
else
  kafka_topics --create --topic lecture-events --partitions 6 --replication-factor 3
fi
kafka_topics --describe --topic lecture-events
echo "Next: ./scripts/run-client.sh keyed"
