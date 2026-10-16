#!/usr/bin/env bash
set -euo pipefail
NODE="${1:-1}"
exec docker exec -it "redis-${NODE}" redis-cli
