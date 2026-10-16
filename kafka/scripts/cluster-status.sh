#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib-kafka.sh
source "$ROOT/scripts/lib-kafka.sh"
echo "=== containers ==="
docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Ports}}' | head -20 || true
echo
if kafka_topics --list >/dev/null 2>&1; then
  echo "=== topics ==="
  kafka_topics --list
  echo
  echo "=== lecture-events (if present) ==="
  kafka_topics --describe --topic lecture-events 2>/dev/null || echo "(run load-topics)"
fi
if kafka_is_kraft; then
  echo
  echo "=== KRaft metadata quorum ==="
  docker exec kafka-1 /opt/kafka/bin/kafka-metadata-quorum.sh --bootstrap-server kafka-1:9092 describe --status || true
elif docker exec zookeeper-1 echo >/dev/null 2>&1; then
  echo
  echo "=== ZooKeeper /brokers/ids ==="
  docker exec zookeeper-1 zookeeper-shell zookeeper-1:2181 ls /brokers/ids || true
  echo "=== ZooKeeper /controller ==="
  docker exec zookeeper-1 zookeeper-shell zookeeper-1:2181 get /controller || true
fi
