#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LANG="${2:-python}"
if [[ "$LANG" == "java" ]]; then
  docker compose --profile java build lecture-java
  docker compose --profile java run --rm lecture-java
  exit 0
fi
docker compose --profile client build lecture-client
docker compose --profile client run --rm lecture-client python api_walkthrough.py
