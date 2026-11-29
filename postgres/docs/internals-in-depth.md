# Internals in depth — PostgreSQL and Citus

Postgres is a **heap + WAL** database. Citus is an **extension** that shards tables across several Postgres instances. Do not describe Citus as “Postgres Raft.” Raft shows up in **Patroni/etcd** (HA of one primary), which this kit does not run.

## 1. Heap pages and MVCC

User tables live in `base/<dboid>/<relfilenode>`. A page is 8 KB. A row version is a **tuple** with `xmin` / `xmax` (creating/deleting transaction ids), not an in-place mutate.

- **INSERT:** new tuple, `xmin = xid`.
- **DELETE:** set `xmax` (logical); space reclaimed later by **VACUUM**.
- **UPDATE:** usually new tuple + `xmax` on the old (unless **HOT** update stays on the same page and indexed columns did not change).

A query takes a **snapshot**: which xids are in-progress / committed. Default isolation `READ COMMITTED` takes a new snapshot per statement. `REPEATABLE READ` / `SERIALIZABLE` hold a snapshot for the transaction (SSI for serializable).

This is **not** an LSM. There is no memtable → SSTable pipeline. Dirty pages sit in `shared_buffers` until a **checkpoint** writes them; **WAL is the durability log**.

## 2. WAL, checkpoints, fsync

Every change appends a WAL record **before** the heap page needs to be durable (`full_page_writes` on first touch after checkpoint). WAL segments are 16 MB under `pg_wal/`.

- `pg_current_wal_lsn()` — byte position in the log.
- Checkpoint: flush dirty buffers, write a redo pointer. `checkpoint_timeout` / `max_wal_size` trigger it.
- Crash: replay WAL from the last checkpoint redo location.

`synchronous_commit=on` (default) waits until WAL is flushed on the **primary**. It does **not** wait for replicas unless `synchronous_standby_names` is set.

## 3. Buffer pool, indexes, vacuum

- `shared_buffers`: Postgres-managed page cache. The OS cache sits underneath.
- Indexes in this kit: **B-tree** (`events_city_idx`). A lookup is down the tree, then heap fetch by tid (unless index-only scan with a visible map).
- **VACUUM:** freeze old xids, remove dead tuples, update visibility map. **Not** compaction of an LSM. `VACUUM FULL` rewrites the table (lock). Wraparound is why freeze exists (`txid` is 32-bit, plus epoch).

## 4. Streaming replication (physical)

A replica is a copy of the **bytes**, not a logical row subscriber (that would be `pglogical` / logical decoding).

1. Primary **walsender** reads WAL and sends it.
2. Replica **walreceiver** writes into `pg_wal` and feeds the **startup** process (redo).
3. `hot_standby=on` allows reads while redo runs (`pg_is_in_recovery() = true`).
4. `pg_stat_replication` on the primary: `state=streaming`, `replay_lsn`.

Slots (`pg_replication_slots`) pin WAL so a disconnected replica can catch up. This kit uses `wal_keep_size=128MB` instead of a required slot so a short `docker stop` still works.

**Promotion:** `pg_promote()` creates a timeline switch (`pg_wal/archive_status`, history file). Other replicas do not magically follow. Production uses **Patroni** (etcd leader election + rewind). Patroni is still **one writer**. Explain it; do not start etcd here.

## 5. Citus: metadata and query path

Citus tables:

| Catalog | Meaning |
| --- | --- |
| `pg_dist_node` | coordinator + workers (name, port, group) |
| `pg_dist_partition` | which table, distribution column, hash vs range vs reference |
| `pg_dist_shard` | shard id + min/max hash token |
| `pg_dist_placement` | shard id → worker group |

`create_distributed_table('events', 'user_id')` assigns hash ranges so `hash(user_id) → shardid → worker`. Shard tables on the worker are real Postgres tables (`events_xxxxx`).

**INSERT path:** coordinator computes the shard, opens a connection to that worker (metadata + connection pool), runs the insert there. **SELECT** with `GROUP BY city`: coordinator builds a **distributed plan**, the **adaptive executor** runs fragment queries on workers, merges.

**Reference table:** replicated to every worker (`create_reference_table`). Dimension lookups do not hop back to the coordinator for each row.

**Colocation:** tables distributed on the same key with the same shard count can join **without** a network shuffle. This kit only shards `events`.

**2PC:** a transaction that touches two shards uses Postgres two-phase commit via the coordinator. That is why “chatty multi-shard OLTP” hurts.

Citus is **not** a new storage engine. Heap/WAL/MVCC still run **on each node**. The distributed concepts are **catalog + planner + executor**.

## 6. What we refuse to pretend

| Product | Role | In this kit |
| --- | --- | --- |
| Postgres streaming | HA / read scale, one writer | **Live** |
| Citus | shard Postgres | **Live** |
| Patroni + etcd | elect the one writer | Explain only |
| Cockroach / Yugabyte | different engines, PG wire | Not Postgres internals — do not demo as “distributed Postgres” |
| Citus MX | workers accept writes | Not enabled |

## 7. Honest mapping to this laptop

You can `ls` `pg_wal`, `pg_stat_replication`, `pg_dist_shard`, stop a worker, promote a replica. You cannot see disk stall, rack-aware shard placement, or a 10 TB vacuum freeze. Treat the structures as real; treat the scale as fake.
