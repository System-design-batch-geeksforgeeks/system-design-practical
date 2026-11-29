#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
# shellcheck source=lib-postgres.sh
source "$ROOT/scripts/lib-postgres.sh"
if postgres_is_citus; then
  echo "Registering Citus workers + distributed/reference tables..."
  docker exec -i pg-coordinator psql -U lecture -d lecture -v ON_ERROR_STOP=1 < "$ROOT/sql/02-citus.sql"
  docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT * FROM citus_get_active_worker_nodes();"
  docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT count(*) AS events FROM events;"
  echo "Next: ./scripts/psql.sh"
  exit 0
fi
if postgres_is_replica_stack; then
  echo "Applying schema on primary (replicas replay WAL)..."
  docker exec -i pg-primary psql -U lecture -d lecture -v ON_ERROR_STOP=1 < "$ROOT/sql/00-schema.sql"
  docker exec -i pg-primary psql -U lecture -d lecture -v ON_ERROR_STOP=1 < "$ROOT/sql/01-sample-data.sql"
  echo "Primary count:"
  docker exec pg-primary psql -U lecture -d lecture -c "SELECT count(*) FROM events;"
  echo "Replica-1 count (should catch up):"
  docker exec pg-replica-1 psql -U lecture -d lecture -c "SELECT count(*) FROM events;" || true
  echo "Next: ./scripts/psql.sh"
  exit 0
fi
echo "No stack is up. ./scripts/cluster-up.sh or ./scripts/cluster-up-citus.sh"
exit 1
