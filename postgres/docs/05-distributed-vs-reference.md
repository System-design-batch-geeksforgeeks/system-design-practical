# 05 — Distributed tables vs reference tables

**Goal:** `create_distributed_table('events', 'user_id')` vs `create_reference_table('cities')`.

## Distributed (sharded)

`events` is split by `hash(user_id)` into shards. A row for `user_id = 7` lives on **one** worker. `GROUP BY city` is planned on the coordinator; tasks run on workers; results merge.

```sql
EXPLAIN VERBOSE
SELECT city, count(*) FROM events GROUP BY city;

SELECT shardid, nodename
FROM pg_dist_shard s
JOIN pg_dist_placement p USING (shardid)
JOIN pg_dist_node n ON n.groupid = p.groupid
WHERE s.logicalrelid = 'events'::regclass
LIMIT 10;
```

Joins on the distribution column (`user_id`) can be **local to a shard** if both tables are colocated. This kit only shards `events`.

## Reference (replicated to every worker)

`cities` is copied to **all** workers so `events.city = cities.city` does not need a cross-worker join for the dimension table.

```sql
SELECT * FROM cities;
SELECT citus_table_type('cities');  -- if available; else inspect pg_dist_partition.partmethod
```

## What the developer does

Still `INSERT INTO events ...` on the coordinator. You do **not** pick a worker. Wrong: SSH to `pg-worker-1` and insert into a shard table (`events_102008` or similar) from the app.

```powershell
.\scripts\run-client.ps1 -Demo citus
```
