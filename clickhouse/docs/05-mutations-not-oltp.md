# 05 — Mutations are not OLTP deletes

**Goal:** `ALTER DELETE` shows up in `system.mutations`. Column stores rewrite parts.

**Time:** 10 minutes.

```sql
SELECT count() FROM lecture.events_local WHERE city = 'berlin';

ALTER TABLE lecture.events_local DELETE WHERE city = 'berlin';

SELECT mutation_id, command, is_done, parts_to_do
FROM system.mutations
WHERE database = 'lecture'
ORDER BY create_time DESC
LIMIT 5;

SELECT count() FROM lecture.events_local WHERE city = 'berlin';
```

Wait until `is_done = 1`. The delete is a **mutation** that applies to parts (and on ReplicatedMergeTree, via the replication log). This is why ClickHouse is a poor OLTP row store.

`ALTER TABLE ... UPDATE` is the same class of operation. Prefer **insert-only + aggregating merge** (or a collapsing/replacing engine) in production lectures; we do not add those engines in v1.

Do not compare this to Cassandra LWT. Different product, different contract.
