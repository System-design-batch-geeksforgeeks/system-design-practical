#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
docker compose --profile client --profile java down
echo "Stopped. jenkins_home kept. Wipe: ./scripts/reset-cluster.sh"
