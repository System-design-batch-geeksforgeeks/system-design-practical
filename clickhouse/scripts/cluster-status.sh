#!/usr/bin/env bash
set -euo pipefail
echo "=== compose ==="
docker compose ps 2>/dev/null || true
docker compose -f docker-compose.sharded.yml ps 2>/dev/null || true
echo
if docker exec ch-01 clickhouse-client --query 'SELECT 1' >/dev/null 2>&1; then
  echo "=== system.clusters ==="
  docker exec ch-01 clickhouse-client -q "SELECT cluster, shard_num, replica_num, host_name FROM system.clusters WHERE cluster='lecture' ORDER BY shard_num, replica_num"
  echo
  echo "=== system.replicas (lecture) ==="
  docker exec ch-01 clickhouse-client -q "SELECT database, table, replica_name, total_replicas, active_replicas, is_readonly FROM system.replicas WHERE database='lecture'" 2>/dev/null || echo "(no replicated tables yet — load-schema)"
  echo
  echo "=== parts ==="
  docker exec ch-01 clickhouse-client -q "SELECT table, count() AS parts, sum(rows) AS rows FROM system.parts WHERE database='lecture' AND active GROUP BY table" 2>/dev/null || true
fi
echo "HTTP ch-01 http://localhost:8123  ch-02 http://localhost:8124"
