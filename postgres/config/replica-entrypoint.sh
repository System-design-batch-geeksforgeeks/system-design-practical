#!/bin/bash
set -euo pipefail
PGDATA="${PGDATA:-/var/lib/postgresql/data}"
until PGPASSWORD="${POSTGRES_PASSWORD:-lecture}" pg_isready -h pg-primary -U lecture >/dev/null 2>&1; do
  echo "replica: waiting for pg-primary..."
  sleep 2
done
if [ ! -s "$PGDATA/PG_VERSION" ]; then
  echo "replica: pg_basebackup from pg-primary..."
  rm -rf "${PGDATA:?}/"*
  gosu postgres env PGPASSWORD="${POSTGRES_PASSWORD:-lecture}" pg_basebackup \
    -h pg-primary -p 5432 -U replicator -D "$PGDATA" -Fp -Xs -P -R --checkpoint=fast
fi
exec docker-entrypoint.sh postgres -c hot_standby=on -c wal_level=replica
