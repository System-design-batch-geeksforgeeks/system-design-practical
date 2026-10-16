#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p data/jenkins_home
echo "Building Jenkins image (plugins) and starting controller..."
docker compose up -d --build
"$ROOT/scripts/wait-healthy.sh"
echo
echo "UI: http://localhost:8082   user=admin  password=lecture"
echo "Next: ./scripts/trigger-build.sh"
