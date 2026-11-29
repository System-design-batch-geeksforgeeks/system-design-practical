# Command index

Run from **`postgres/`**. PowerShell: `Set-ExecutionPolicy -Scope Process Bypass` once per window.

## Lifecycle

```powershell
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
.\scripts\cluster-status.ps1
.\scripts\psql.ps1
.\scripts\cluster-up-citus.ps1
.\scripts\cluster-down.ps1
.\scripts\reset-cluster.ps1
```

## Streaming replication

```powershell
docker exec pg-primary psql -U lecture -d lecture -c "SELECT * FROM pg_stat_replication;"
docker exec pg-replica-1 psql -U lecture -d lecture -c "SELECT pg_is_in_recovery();"
docker stop pg-primary
docker exec pg-replica-1 psql -U lecture -d lecture -c "SELECT pg_promote();"
```

## Citus

```powershell
docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT citus_version();"
docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT * FROM citus_get_active_worker_nodes();"
docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT logicalrelid, shardid FROM pg_dist_shard LIMIT 20;"
docker stop pg-worker-2
```

## Clients

```powershell
.\scripts\run-client.ps1 -Demo sql
.\scripts\run-client.ps1 -Demo sql -Lang java
.\scripts\run-client.ps1 -Demo replica
.\scripts\run-client.ps1 -Demo citus
```
