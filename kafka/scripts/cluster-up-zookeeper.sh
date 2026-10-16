#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib-kafka.sh
source "$ROOT/scripts/lib-kafka.sh"
stop_other_kafka
mkdir -p data/zk/zk-{1,2,3} data/zk/kafka-{1,2,3}
echo "Starting 3 ZooKeeper + 3 Kafka brokers (classic)..."
docker compose -f docker-compose.zookeeper.yml up -d
"$ROOT/scripts/wait-healthy.sh" 180
echo
"$ROOT/scripts/cluster-status.sh"
echo
echo "Next: ./scripts/load-topics.sh"
