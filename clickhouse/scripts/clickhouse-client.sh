#!/usr/bin/env bash
set -euo pipefail
NODE="${1:-01}"
exec docker exec -it "ch-${NODE}" clickhouse-client
