#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib-nginx.sh
source "$ROOT/scripts/lib-nginx.sh"
DEMO="${1:?usage: run-client.sh hit|hash|leastconn|custom [python|java]}"
LANG="${2:-python}"
if nginx_is_openresty; then
  COMPOSE=(docker compose -f docker-compose.openresty.yml)
else
  COMPOSE=(docker compose)
fi
if [[ "$LANG" == "java" ]]; then
  "${COMPOSE[@]}" --profile java build lecture-java
  case "$DEMO" in
    hit) "${COMPOSE[@]}" --profile java run --rm lecture-java lecture.nginx.HitWalkthrough ;;
    *) echo "java demos: hit"; exit 1 ;;
  esac
  exit 0
fi
"${COMPOSE[@]}" --profile client build lecture-client
case "$DEMO" in
  hit) "${COMPOSE[@]}" --profile client run --rm lecture-client python hit_walkthrough.py ;;
  hash) "${COMPOSE[@]}" --profile client run --rm lecture-client python hash_walkthrough.py ;;
  leastconn) "${COMPOSE[@]}" --profile client run --rm lecture-client python leastconn_walkthrough.py ;;
  custom) "${COMPOSE[@]}" --profile client run --rm lecture-client python custom_walkthrough.py ;;
  *) echo "python demos: hit|hash|leastconn|custom"; exit 1 ;;
esac
