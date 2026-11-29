# Infra playbook — PostgreSQL (perspective 2)

Labs **01–05**. Internals: [internals-in-depth.md](internals-in-depth.md). Developer SQL: [developer-guide.md](developer-guide.md).

## Streaming replicas

```powershell
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
.\scripts\cluster-status.ps1
docker exec pg-primary psql -U lecture -d lecture -c "SELECT * FROM pg_stat_replication;"
docker stop pg-replica-2
# status: one subscriber left
docker start pg-replica-2
docker stop pg-primary
docker exec pg-replica-1 psql -U lecture -d lecture -c "SELECT pg_promote();"
```

Disk: `postgres\data\pg-primary\base` (heap), `pg_wal` (WAL).

## Citus (exclusive)

```powershell
.\scripts\reset-cluster.ps1
.\scripts\cluster-up-citus.ps1
.\scripts\load-schema.ps1
docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT * FROM citus_get_active_worker_nodes();"
docker stop pg-worker-2
# queries that need that worker’s shards fail or stall — show it, then start again
docker start pg-worker-2
```

## Recover

| Symptom | Action |
| --- | --- |
| replica never ready | primary auth / `docker logs pg-replica-1`; reset |
| port in use | leftover Postgres/Citus — `cluster-down` |
| `citus_add_node` already exists | already loaded; or `reset-cluster` |
| mixed compose files | `reset-cluster` |
