#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib-postgres.sh
source "$ROOT/scripts/lib-postgres.sh"
DEMO="${1:?usage: run-client.sh sql|replica|citus [python|java]}"
LANG="${2:-python}"
if postgres_is_citus; then
  COMPOSE=(docker compose -f docker-compose.citus.yml)
elif postgres_is_replica_stack; then
  COMPOSE=(docker compose)
else
  echo "No stack is up."; exit 1
fi
if [[ "$LANG" == "java" ]]; then
  "${COMPOSE[@]}" --profile java build lecture-java
  case "$DEMO" in
    sql) "${COMPOSE[@]}" --profile java run --rm lecture-java lecture.postgres.SqlWalkthrough ;;
    *) echo "java demos: sql"; exit 1 ;;
  esac
  exit 0
fi
"${COMPOSE[@]}" --profile client build lecture-client
case "$DEMO" in
  sql) "${COMPOSE[@]}" --profile client run --rm lecture-client python sql_walkthrough.py ;;
  replica) "${COMPOSE[@]}" --profile client run --rm lecture-client python replica_read.py ;;
  citus) "${COMPOSE[@]}" --profile client run --rm lecture-client python citus_walkthrough.py ;;
  *) echo "python demos: sql|replica|citus"; exit 1 ;;
esac
