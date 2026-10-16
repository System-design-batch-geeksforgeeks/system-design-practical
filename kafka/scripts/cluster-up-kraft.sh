#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib-kafka.sh
source "$ROOT/scripts/lib-kafka.sh"
stop_other_kafka
mkdir -p data/kraft/kafka-1 data/kraft/kafka-2 data/kraft/kafka-3
echo "Starting 3-broker KRaft cluster (no ZooKeeper)..."
docker compose -f docker-compose.kraft.yml up -d kafka-1 kafka-2 kafka-3
"$ROOT/scripts/wait-healthy.sh"
echo
"$ROOT/scripts/cluster-status.sh"
echo
echo "Next: ./scripts/load-topics.sh"
