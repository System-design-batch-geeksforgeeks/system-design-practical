# shellcheck shell=bash
postgres_is_citus() {
  docker exec pg-coordinator pg_isready -U lecture -d lecture >/dev/null 2>&1
}

postgres_is_replica_stack() {
  docker exec pg-primary pg_isready -U lecture -d lecture >/dev/null 2>&1
}

postgres_compose() {
  if postgres_is_citus; then
    docker compose -f docker-compose.citus.yml "$@"
  else
    docker compose "$@"
  fi
}

postgres_psql_host() {
  if postgres_is_citus; then
    echo pg-coordinator
  else
    echo pg-primary
  fi
}
