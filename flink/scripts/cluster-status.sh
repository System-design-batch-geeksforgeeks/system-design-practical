#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "=== compose ==="
docker compose ps
echo
echo "=== TaskManagers via REST ==="
docker exec flink-jobmanager bash -c 'cat < /dev/null > /dev/tcp/127.0.0.1/8081' 2>/dev/null || true
docker exec flink-jobmanager flink list -a || true
echo
echo "=== checkpoint dir (host) ==="
ls -la "$ROOT/data/checkpoints" 2>/dev/null || echo "(empty until a job checkpoints)"
echo "UI: http://localhost:8081"
