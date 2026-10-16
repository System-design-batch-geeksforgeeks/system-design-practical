#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "Loading lecture keyspace and tables..."
docker exec -i cassandra-1 cqlsh < "$ROOT/cql/00-init.cql"
echo "Loading sample users..."
docker exec -i cassandra-1 cqlsh < "$ROOT/cql/01-sample-data.cql"
echo "Schema loaded. Open cqlsh with: ./scripts/cqlsh.sh"
