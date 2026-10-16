#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p data/checkpoints jobs
echo "Starting Flink JobManager + 2 TaskManagers..."
docker compose up -d
"$ROOT/scripts/wait-healthy.sh"
echo
"$ROOT/scripts/cluster-status.sh"
echo
echo "UI: http://localhost:8081"
echo "Next: ./scripts/submit-job.sh wordcount"
