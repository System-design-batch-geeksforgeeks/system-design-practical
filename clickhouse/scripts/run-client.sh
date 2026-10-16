#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
DEMO="${1:?usage: run-client.sh batch|aggregate|replica|sql [python|java]}"
LANG="${2:-python}"
if [[ "$LANG" == "java" ]]; then
  docker compose --profile java build lecture-java
  case "$DEMO" in
    sql) docker compose --profile java run --rm lecture-java lecture.clickhouse.SqlWalkthrough ;;
    *) echo "java demos: sql"; exit 1 ;;
  esac
  exit 0
fi
COMPOSE=(docker compose)
if docker exec ch-03 clickhouse-client --query 'SELECT 1' >/dev/null 2>&1; then
  COMPOSE=(docker compose -f docker-compose.sharded.yml)
fi
"${COMPOSE[@]}" --profile client build lecture-client
case "$DEMO" in
  batch) "${COMPOSE[@]}" --profile client run --rm lecture-client python batch_insert.py ;;
  aggregate) "${COMPOSE[@]}" --profile client run --rm lecture-client python aggregate.py ;;
  replica) "${COMPOSE[@]}" --profile client run --rm lecture-client python replica_read.py ;;
  sql) "${COMPOSE[@]}" --profile client run --rm lecture-client python sql_walkthrough.py ;;
  *) echo "unknown demo: $DEMO"; exit 1 ;;
esac
