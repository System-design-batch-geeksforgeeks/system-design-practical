#!/usr/bin/env bash
set -euo pipefail
docker exec flink-jobmanager flink list -a
