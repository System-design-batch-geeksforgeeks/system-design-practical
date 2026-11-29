# 03 — Promote a replica (manual, not Patroni)

**Goal:** See that failover is **promote one standby**, not elect a shard leader. This is **not** Citus and **not** Raft.

**Time:** 10 minutes.

## Fail the primary

```powershell
docker stop pg-primary
```

Replicas still serve **reads** (`SELECT count(*) FROM events`) until WAL they already have runs out of… they already have a copy. Writes fail (no primary).

## Promote replica-1

```powershell
docker exec pg-replica-1 psql -U lecture -d lecture -c "SELECT pg_promote();"
docker exec pg-replica-1 psql -U lecture -d lecture -c "SELECT pg_is_in_recovery();"
```

`pg_is_in_recovery()` should become `f`. Insert a row. replica-2 is **not** automatically following the new primary — you would `pg_rewind` / resubscribe. **Say that out loud.**

## What we do not run: Patroni

Patroni is an HA **controller**: etcd/Consul leader election, `pg_ctl promote`, rewind, connection routing (`postgres` vs `replica` slots). It still leaves you with **one writer**. That is the HA story. Citus is the **sharding** story. Do not mix the words.

This kit stops at `pg_promote()` so the mechanism is visible. Then `.\scripts\reset-cluster.ps1` before the Citus labs.

```powershell
.\scripts\reset-cluster.ps1
```
