#!/usr/bin/env bash
set -euo pipefail
echo "=== compose ==="
docker compose ps
echo
echo "=== last builds ==="
curl -sf -u admin:lecture http://localhost:8082/job/lecture-pipeline/api/json | head -c 800 || true
echo
echo "UI: http://localhost:8082"
