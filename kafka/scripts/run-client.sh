#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib-kafka.sh
source "$ROOT/scripts/lib-kafka.sh"
DEMO="${1:?usage: run-client.sh <demo> [python|java]}"
LANG="${2:-python}"
if kafka_is_kraft; then
  COMPOSE=(docker compose -f docker-compose.kraft.yml)
else
  COMPOSE=(docker compose -f docker-compose.zookeeper.yml)
fi

run_py() {
  "${COMPOSE[@]}" --profile client build lecture-client
  "${COMPOSE[@]}" --profile client run --rm lecture-client python "$1"
}

run_java() {
  "${COMPOSE[@]}" --profile java build lecture-java
  "${COMPOSE[@]}" --profile java run --rm lecture-java "$1"
}

if [[ "$LANG" == "java" ]]; then
  case "$DEMO" in
    admin) run_java lecture.kafka.AdminWalkthrough ;;
    producer) run_java lecture.kafka.ProducerWalkthrough ;;
    consumer) run_java lecture.kafka.ConsumerWalkthrough ;;
    keyed) run_java lecture.kafka.KeyedWalkthrough ;;
    *) echo "java demos: admin|producer|consumer|keyed"; exit 1 ;;
  esac
  exit 0
fi

case "$DEMO" in
  keyed) run_py keyed_partition.py ;;
  group) run_py consumer_group.py ;;
  acks) run_py acks_demo.py ;;
  commit) run_py commit_demo.py ;;
  admin) run_py admin_walkthrough.py ;;
  producer) run_py producer_walkthrough.py ;;
  consumer) run_py consumer_walkthrough.py ;;
  *) echo "python demos: keyed|group|acks|commit|admin|producer|consumer"; exit 1 ;;
esac
