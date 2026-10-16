#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
DEMO="${1:?usage: run-client.sh fof|upsert|query [python|java]}"
LANG="${2:-python}"
if [[ "$LANG" == "java" ]]; then
  docker compose --profile java build lecture-java
  docker compose --profile java run --rm lecture-java lecture.dgraph.QueryWalkthrough
  exit 0
fi
docker compose --profile client build lecture-client
case "$DEMO" in
  fof) docker compose --profile client run --rm lecture-client python friends_of_friends.py ;;
  upsert) docker compose --profile client run --rm lecture-client python upsert_email.py ;;
  query) docker compose --profile client run --rm lecture-client python query_walkthrough.py ;;
  *) echo "unknown"; exit 1 ;;
esac
