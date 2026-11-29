# 04 — Citus coordinator + workers

**Goal:** Postgres with the **Citus extension**: one coordinator, two workers, hash-sharded table.

**Time:** 15 minutes. Exclusive with the replica stack.

Citus is still PostgreSQL (same wire protocol, same SQL). Workers are PostgreSQL instances that store **shards**. The coordinator stores **metadata** (`pg_dist_*`) and plans queries.

Official images: [`citusdata/citus`](https://hub.docker.com/r/citusdata/citus/). This kit does **not** mount `docker.sock`; `load-schema` calls `citus_add_node`.

```powershell
.\scripts\reset-cluster.ps1
.\scripts\cluster-up-citus.ps1
.\scripts\load-schema.ps1
.\scripts\cluster-status.ps1
```

```sql
SELECT citus_version();
SELECT * FROM citus_get_active_worker_nodes();
SELECT logicalrelid, shardid FROM pg_dist_shard WHERE logicalrelid = 'events'::regclass;
```

You should see many `events` shard ids placed on the two workers.

Apps connect to **localhost:15432** (coordinator), not to workers. Same as Kafka clients bootstrapping brokers rather than Zookeeper.

## Honest limits

- Coordinator is **not** HA here (no Patroni in front of it).
- Two workers, tiny shards, one kernel.
- Not Citus MX (writes directly to workers).
