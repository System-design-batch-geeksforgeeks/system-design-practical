# 02 — WAL, LSN, replay

**Goal:** Name the bytes that replication copies. Pair with [internals-in-depth.md](internals-in-depth.md).

## On the primary

```sql
SHOW wal_level;
SELECT pg_current_wal_lsn();
SELECT slot_name, restart_lsn FROM pg_replication_slots;  -- may be empty; we use wal_keep_size
```

WAL files live under `postgres/data/pg-primary/pg_wal/` (16 MB segments). A replica is a process applying those records, not a second heap that you INSERT into.

## Insert and watch LSN move

```sql
INSERT INTO users (username, email, city)
VALUES ('wal-demo', 'wal@example.com', 'delhi');
SELECT pg_current_wal_lsn();
```

On replica-1:

```sql
SELECT pg_last_wal_replay_lsn();
SELECT * FROM users WHERE username = 'wal-demo';
```

`pg_stat_replication.replay_lsn` on the primary is the replica’s applied position **as the primary knows it**.

## Crash recovery is the same machinery

A restart of the primary also replays WAL from the last checkpoint. Replication is “keep doing recovery on another process.”

## Sync vs async (this kit)

Default is **async**. `synchronous_standby_names` is unset. A `COMMIT` can return before a replica has the record. Lab-honest: we do not pretend `acks=all`.
