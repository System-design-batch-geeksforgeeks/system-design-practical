# Internals in depth — ClickHouse

Column store + sparse primary index + (optional) Raft via Keeper. Not a row-store with indexes bolted on.

## 1. MergeTree granules and sparse index

`ORDER BY (city, event_time)` sorts data **inside a part**. Marks every `index_granularity` rows (8192 here). The primary index is **sparse**: one mark per granule, held in memory. A query with `PREWHERE city = 'delhi'` binary-searches marks and **skips granules**. It is not a B-tree of every row.

Wide vs compact parts: compact packs several columns together (small inserts); wide is one file per column (large parts). `system.parts.format`.

## 2. Parts, partitions, merge

`PARTITION BY toYYYYMM(event_time)` → directory per month. Inserts create **immutable parts**. Background merges combine parts (like LSM compaction, different policy). `OPTIMIZE FINAL` forces merge (lecture only).

On disk: `clickhouse/data/ch-01/store/<uuid>/` — `.bin` columns, `.mrk` marks, checksums.

## 3. Replication: ReplicatedMergeTree + Keeper

ZooKeeper-style coordination but **ClickHouse Keeper** (Raft). Path `/clickhouse/tables/{shard}/events` + `{replica}` id.

- Insert on one replica → log entry in Keeper → other replica **fetches parts** (interserver HTTP :9009).
- Leader for a replica set is **not** a write proxy for clients; any replica may accept inserts (then replicate). `system.replicas` shows log pointers.
- Lost Keeper quorum → replicas go **readonly**. Data is still on disk; metadata/replication log is what Keeper holds.

## 4. Distributed engine

`ENGINE = Distributed(lecture, lecture, events_local, cityHash64(city))` is a **router**. `cityHash64` picks shard. `internal_replication=true` means insert one replica, let replication copy. `shardNum()` in a SELECT shows which shard ran the subquery. The Distributed table stores **nothing**.

## 5. Mutations

`ALTER DELETE/UPDATE` enqueue **mutations** (`system.mutations`). They rewrite parts. This is why CH is a bad OLTP updater.

## 6. Query pipeline (sketch)

Parser → analyzer → interpreter. Vectorized execution over column blocks. `PREWHERE` strips granules before reading other columns. Compression codecs (LZ4 default) sit on column files — `system.columns` compressed vs uncompressed bytes.

## 7. Keeper Raft (not Kafka KRaft, not CH replication itself)

Three Keeper nodes (`keeper-1..3`) form a **Raft** group. One is leader; the others are followers. ClickHouse servers are **clients** of Keeper (ZooKeeper protocol). Replication *log* (which parts exist, who is leader replica for merges) lives in Keeper znodes. The **parts** live on ClickHouse disks and copy over HTTP. Split-brain of Keeper (lose 2 of 3) → CH replicas readonly. That is the distributed-system lesson in lab 03.
