#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
docker compose --profile client build lecture-client
docker compose --profile client run --rm lecture-client python rest_walkthrough.py
