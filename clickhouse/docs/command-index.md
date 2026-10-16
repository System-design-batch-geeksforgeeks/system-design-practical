# Command index

Run from **`clickhouse/`**. PowerShell: `Set-ExecutionPolicy -Scope Process Bypass` once per window.

## Lifecycle

```powershell
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
.\scripts\cluster-status.ps1
.\scripts\clickhouse-client.ps1
.\scripts\clickhouse-client.ps1 -Node 02
.\scripts\cluster-up-sharded.ps1
.\scripts\cluster-down.ps1
.\scripts\reset-cluster.ps1
```

## SQL

```sql
SELECT * FROM system.clusters WHERE cluster='lecture';
SELECT * FROM system.replicas WHERE database='lecture';
SELECT * FROM system.parts WHERE database='lecture' AND active;
EXPLAIN indexes = 1 SELECT count() FROM lecture.events_local PREWHERE city = 'delhi';
ALTER TABLE lecture.events_local DELETE WHERE city = 'berlin';
SELECT * FROM system.mutations WHERE database='lecture';
```

```powershell
curl "http://localhost:8123/?query=SELECT+1"
docker stop ch-02
docker start ch-02
```

## Clients

```powershell
.\scripts\run-client.ps1 -Demo aggregate
.\scripts\run-client.ps1 -Demo replica
.\scripts\run-client.ps1 -Demo batch
.\scripts\run-client.ps1 -Demo sql
.\scripts\run-client.ps1 -Demo sql -Lang java
```
