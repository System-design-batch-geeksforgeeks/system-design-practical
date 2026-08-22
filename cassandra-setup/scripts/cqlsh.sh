#!/usr/bin/env bash
set -euo pipefail
NODE="${1:-1}"
docker exec -it "cassandra-${NODE}" cqlsh
