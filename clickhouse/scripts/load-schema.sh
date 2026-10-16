#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "Applying sql/00-schema.sql ON CLUSTER..."
docker exec -i ch-01 clickhouse-client --multiquery < "$ROOT/sql/00-schema.sql"
echo "Loading sample rows on ch-01 (replicates to ch-02)..."
docker exec -i ch-01 clickhouse-client --multiquery < "$ROOT/sql/01-sample-data.sql"
echo "Rows on ch-01 / ch-02:"
docker exec ch-01 clickhouse-client -q "SELECT hostName() AS h, count() FROM lecture.events_local"
docker exec ch-02 clickhouse-client -q "SELECT hostName() AS h, count() FROM lecture.events_local"
echo "Next: ./scripts/clickhouse-client.sh"
