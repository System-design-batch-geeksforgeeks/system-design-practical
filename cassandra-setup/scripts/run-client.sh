#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
DEMO="${1:?usage: run-client.sh token|coordinator|coordinator-rr|lwt}"
docker compose --profile client build lecture-client
case "$DEMO" in
  token) docker compose --profile client run --rm lecture-client python token_aware_demo.py ;;
  coordinator) docker compose --profile client run --rm lecture-client python coordinator_demo.py ;;
  coordinator-rr) docker compose --profile client run --rm lecture-client python coordinator_demo.py --round-robin ;;
  lwt) docker compose --profile client run --rm lecture-client python lwt_race.py ;;
  *) echo "unknown demo: $DEMO"; exit 1 ;;
esac
