# 01 — Bring up 1 shard × 2 replicas

**Goal:** Two ClickHouse servers, three Keepers, `system.clusters` shows shard 1 twice.

**Time:** 10 minutes (image pull extra on first boot).

## Why this is OLAP, not Cassandra

Each `ch-*` process owns **parts** on disk (column files). Keeper is a Raft coordination service for **replication log + DDL**, not a row store. There is no token ring.

## Start

```powershell
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
```

What this does:

1. Starts **keeper-1..3** (quorum 2)
2. Starts **ch-01** and **ch-02** with macros `shard=01`, different `{replica}` names
3. `CREATE TABLE ... ON CLUSTER lecture` — DDL via Keeper
4. Inserts 8000 rows on ch-01; they replicate to ch-02

```powershell
.\scripts\cluster-status.ps1
```

You want two rows in `system.clusters` for `lecture`, and `events_local` with `active_replicas = 2`.

```powershell
.\scripts\clickhouse-client.ps1
```

```sql
SELECT cluster, shard_num, replica_num, host_name
FROM system.clusters
WHERE cluster = 'lecture';

SELECT count() FROM lecture.events_local;
```

Host HTTP: http://localhost:8123/ping  → `Ok.`

```powershell
curl http://localhost:8123/?query=SELECT+1
```

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| Readonly replica | Keepers not ready; wait, `docker logs ch-01 --tail 50` |
| `ON CLUSTER` hangs | Keeper quorum; `docker ps` all three keepers |
| Port 8123 busy | Another CH or leftover compose |
