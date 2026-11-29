#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=lib-postgres.sh
source "$ROOT/scripts/lib-postgres.sh"
host="$(postgres_psql_host)"
exec docker exec -it "$host" psql -U lecture -d lecture
