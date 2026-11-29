#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib-postgres.sh
source "$ROOT/scripts/lib-postgres.sh"
echo "=== compose ==="
docker compose ps 2>/dev/null || true
docker compose -f docker-compose.citus.yml ps 2>/dev/null || true
echo
if postgres_is_citus; then
  echo "=== citus_version ==="
  docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT citus_version();"
  echo "=== workers ==="
  docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT * FROM citus_get_active_worker_nodes();" 2>/dev/null || echo "(load-schema to register workers)"
  echo "=== pg_dist_shard (if tables exist) ==="
  docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT logicalrelid, shardid FROM pg_dist_shard ORDER BY 1, 2 LIMIT 20;" 2>/dev/null || true
  echo "Host: localhost:15432  (coordinator). Workers 15433/15434."
  exit 0
fi
if postgres_is_replica_stack; then
  echo "=== pg_stat_replication (on primary) ==="
  docker exec pg-primary psql -U lecture -d lecture -c "SELECT application_name, client_addr, state, sync_state, replay_lsn FROM pg_stat_replication;"
  echo "=== pg_is_in_recovery (replicas should be t) ==="
  docker exec pg-primary psql -U lecture -d lecture -c "SELECT inet_server_addr(), pg_is_in_recovery();" || true
  docker exec pg-replica-1 psql -U lecture -d lecture -c "SELECT inet_server_addr(), pg_is_in_recovery();" || true
  docker exec pg-replica-2 psql -U lecture -d lecture -c "SELECT inet_server_addr(), pg_is_in_recovery();" || true
  echo "Host: localhost:15432 primary, 15433/15434 replicas."
  exit 0
fi
echo "No stack is up."
