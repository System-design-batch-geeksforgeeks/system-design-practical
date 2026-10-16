# 04 — Distributed table and sharding

**Goal:** `lecture.events` is Distributed. Local table is the store. Optional 2×2 overlay.

**Time:** 15 minutes default; +20 minutes for shard 2.

On the **1-shard** stack, Distributed still works: every city hashes to the only shard.

```sql
SHOW CREATE TABLE lecture.events;

SELECT city, count() FROM lecture.events GROUP BY city;
SELECT city, count() FROM lecture.events_local GROUP BY city;
```

Counts match. The Distributed engine **forwards**; it does not store.

```sql
SELECT shardNum(), city, count()
FROM lecture.events
GROUP BY shardNum(), city;
```

All `shardNum()` = 1 until you add shard 2.

## Two-shard overlay (optional)

Exclusive compose (same host ports for ch-01/ch-02). **Wipe if 1-shard data was already written with the old `remote_servers` shape** — safest:

```powershell
.\scripts\reset-cluster.ps1
.\scripts\cluster-up-sharded.ps1
.\scripts\load-schema.ps1
```

Then:

```sql
-- or docker exec -i ch-01 clickhouse-client --multiquery < sql/02-distributed.sql
SELECT shardNum() AS shard, city, count()
FROM lecture.events
GROUP BY shard, city
ORDER BY shard, city;
```

`cityHash64(city)` sends each city to one shard. Replicas **inside** a shard still copy parts.

**Teaching correction:** extra shards are **scale-out of storage/CPU**, not “more HA.” HA on a shard is the second replica.
