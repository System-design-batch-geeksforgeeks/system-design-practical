#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
DEMO="${1:?usage: run-client.sh token|coordinator|coordinator-rr|lwt|crud [python|java]}"
LANG="${2:-python}"
if [[ "$LANG" == "java" ]]; then
  docker compose --profile java build lecture-java
  case "$DEMO" in
    crud) docker compose --profile java run --rm lecture-java lecture.cassandra.CrudWalkthrough ;;
    token) docker compose --profile java run --rm lecture-java lecture.cassandra.TokenWalkthrough ;;
    *) echo "java demos: crud|token"; exit 1 ;;
  esac
  exit 0
fi
docker compose --profile client build lecture-client
case "$DEMO" in
  token) docker compose --profile client run --rm lecture-client python token_aware_demo.py ;;
  coordinator) docker compose --profile client run --rm lecture-client python coordinator_demo.py ;;
  coordinator-rr) docker compose --profile client run --rm lecture-client python coordinator_demo.py --round-robin ;;
  lwt) docker compose --profile client run --rm lecture-client python lwt_race.py ;;
  crud) docker compose --profile client run --rm lecture-client python crud_walkthrough.py ;;
  *) echo "unknown demo: $DEMO"; exit 1 ;;
esac
