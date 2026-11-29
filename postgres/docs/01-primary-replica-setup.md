# 01 — Primary + two hot standbys

**Goal:** One writable primary, two replicas replaying WAL. `pg_is_in_recovery()` is false on primary, true on replicas.

**Time:** 10 minutes (image pull extra).

## Why this is not Citus yet

Vanilla Postgres has **one writer**. Replicas are for reads and failover, not for sharding. Distributed SQL is lab 04.

## Start

```powershell
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
.\scripts\cluster-status.ps1
```

You want two rows in `pg_stat_replication` (`streaming`) and `SELECT count(*) FROM events` matching on primary and replica-1.

```powershell
.\scripts\psql.ps1
```

```sql
SELECT pg_is_in_recovery();
SELECT application_name, state, replay_lsn FROM pg_stat_replication;
```

On a replica (`docker exec -it pg-replica-1 psql -U lecture -d lecture`):

```sql
SELECT pg_is_in_recovery();  -- t
SELECT count(*) FROM events;
```

## Honest limit

All three processes share one kernel and one disk. Lag you see is replay delay, not a WAN.
