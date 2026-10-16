#!/usr/bin/env bash
set -euo pipefail
ID="${1:?usage: cancel-job.sh <jobId>}"
docker exec flink-jobmanager flink cancel "$ID"
