#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
DEMO="${1:?usage: run-client.sh cache|pubsub|streams|cluster|commands [python|java]}"
LANG="${2:-python}"
COMPOSE=(docker compose)
if docker exec redis-c1 redis-cli ping >/dev/null 2>&1; then
  COMPOSE=(docker compose -f docker-compose.cluster.yml)
fi
if [[ "$LANG" == "java" ]]; then
  docker compose --profile java build lecture-java
  case "$DEMO" in
    commands) docker compose --profile java run --rm lecture-java lecture.redis.CommandsWalkthrough ;;
    cache) docker compose --profile java run --rm lecture-java lecture.redis.CacheWalkthrough ;;
    *) echo "java demos: commands|cache (replica stack)"; exit 1 ;;
  esac
  exit 0
fi
"${COMPOSE[@]}" --profile client build lecture-client
case "$DEMO" in
  cache) "${COMPOSE[@]}" --profile client run --rm lecture-client python cache_aside.py ;;
  pubsub) "${COMPOSE[@]}" --profile client run --rm lecture-client python pubsub_demo.py ;;
  streams) "${COMPOSE[@]}" --profile client run --rm lecture-client python stream_demo.py ;;
  cluster) "${COMPOSE[@]}" --profile client run --rm lecture-client python cluster_slots.py ;;
  commands) "${COMPOSE[@]}" --profile client run --rm lecture-client python commands_walkthrough.py ;;
  *) echo "unknown demo: $DEMO"; exit 1 ;;
esac
