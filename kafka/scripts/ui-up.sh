#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib-kafka.sh
source "$ROOT/scripts/lib-kafka.sh"
if kafka_is_kraft; then
  docker compose -f docker-compose.kraft.yml --profile ui up -d kafka-ui
else
  docker compose -f docker-compose.zookeeper.yml --profile ui up -d kafka-ui
fi
echo "Kafka UI: http://localhost:8090"
