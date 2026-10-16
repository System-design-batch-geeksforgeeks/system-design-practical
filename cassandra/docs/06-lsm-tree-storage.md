# 06 — LSM tree: how data is stored and retrieved (infra)

**Goal:** Watch a write land in commitlog + memtable, flush to immutable SSTables, compact, and leave a tombstone on delete. Then follow a read across those structures.

**Time:** 30–40 minutes. This is the “open File Explorer” lab.

## Say this first

Cassandra’s **local** engine (inside one node) is an LSM tree, not a B-tree updater-in-place like classic PostgreSQL heap pages.

```text
Write path (one replica):
  mutation --> commitlog (disk, sequential, crash recovery)
            --> memtable  (memory, sorted)
                 |
                 | flush (size, time, or nodetool flush)
                 v
            SSTable files (immutable)
                 |
                 | compaction (merge, drop tombstones when safe)
                 v
            fewer, larger SSTables
```

```text
Read path (one replica):
  memtable + all relevant SSTables
    Bloom filter  (maybe skip this file)
    partition index / trie (find offset)
    Data.db       (read the partition)
  merge by timestamp (last write wins)
```

SSTables are **not** the cluster sharding unit. Sharding already happened (lab 03). SSTables are how **one node** stores **its** copy of a table.

## Lab A — Write is invisible on SSTables until flush

Pick one node and one partition (`device_id` is the partition key):

```powershell
.\scripts\cqlsh.ps1
```

```cql
INSERT INTO lecture.sensor_readings (device_id, reading_ts, temperature, note)
VALUES ('thermostat-1', toTimestamp(now()), 28.1, 'first');
```

Do **not** flush yet. In another terminal:

```powershell
docker exec cassandra-1 nodetool tablestats lecture.sensor_readings
```

Read:

- `Memtable cell count` / `Memtable data size` — should be > 0  
- `SSTable count` — may still be 0 for this table  

File Explorer:

```text
.\data\node1\data\lecture\sensor_readings-<uuid>\
```

Empty or no `*Data.db`. The write **is** durable: look at commitlog timestamps:

```text
.\data\node1\commitlog\
```

```powershell
docker exec cassandra-1 ls -lah /var/lib/cassandra/commitlog
```

Commitlog files are binary. Do not try to Open With Notepad. The teaching point: **WAL on disk, table data still in RAM**.

## Lab B — Flush: memtable becomes SSTable

```powershell
docker exec cassandra-1 nodetool flush lecture sensor_readings
docker exec cassandra-1 nodetool tablestats lecture.sensor_readings
```

`Memtable cell count` drops; `SSTable count` becomes 1. Explorer now shows a family of files, for example:

| File | Role |
| --- | --- |
| `*-Data.db` | The values |
| `*-Partitions.db` / `*-Index.db` | Find a partition inside Data.db (format depends on SSTable version; Cassandra 5 often uses **BTI**) |
| `*-Filter.db` | Bloom filter |
| `*-Statistics.db` | Histograms for the planner |
| `*-TOC.txt` | List of components |

Dump:

```powershell
.\scripts\dump-sstable.ps1 -Keyspace lecture -Table sensor_readings -Node 1
```

You should see `thermostat-1` and `28.1`. Repeat dump on node 2 and 3 after flushing them — RF=3 copies.

```powershell
docker exec cassandra-2 nodetool flush lecture sensor_readings
docker exec cassandra-3 nodetool flush lecture sensor_readings
```

## Lab C — Updates do not edit the old file (LSM punchline)

```cql
INSERT INTO lecture.sensor_readings (device_id, reading_ts, temperature, note)
VALUES ('thermostat-1', toTimestamp(now()), 30.0, 'second');
```

Flush **again**:

```powershell
docker exec cassandra-1 nodetool flush lecture sensor_readings
docker exec cassandra-1 nodetool tablestats lecture.sensor_readings
```

`SSTable count` is **2** (until compaction). Explorer: two generations of `*Data.db`. Dump **both** if the script only dumps the first; manually:

```powershell
docker exec cassandra-1 sh -c "ls -1 /var/lib/cassandra/data/lecture/sensor_readings-*/*Data.db"
```

```powershell
docker exec cassandra-1 sh -c 'for f in /var/lib/cassandra/data/lecture/sensor_readings-*/*Data.db; do echo ==== $f; /opt/cassandra/tools/bin/sstabledump "$f"; done'
```

Old temperature and new temperature coexist on disk. A read **merges** by clustering key + timestamp.

Make compaction easy to trigger (default `min_threshold` is 4):

```cql
ALTER TABLE lecture.sensor_readings
  WITH compaction = {
    'class': 'SizeTieredCompactionStrategy',
    'min_threshold': '2',
    'max_threshold': '32'
  };
```

Force merge:

```powershell
docker exec cassandra-1 nodetool compact lecture sensor_readings
docker exec cassandra-1 nodetool tablestats lecture.sensor_readings
```

`SSTable count` should fall (often to 1). Dump the survivor: latest values remain; obsolete cells are gone (or marked as expected after merge).

Compaction logs:

```powershell
docker logs cassandra-1 --since 5m 2>&1 | Select-String -Pattern "Compact"
```

## Lab D — Delete = tombstone, not a hole punch

```cql
DELETE FROM lecture.sensor_readings
WHERE device_id = 'thermostat-1';
```

Flush:

```powershell
docker exec cassandra-1 nodetool flush lecture sensor_readings
```

Dump. You should see a **tombstone** (`deletion_info` / `markedForDeleteAt` style JSON), not silence. If a down replica still has the old row, the tombstone is what stops it resurrecting after it comes back — until `gc_grace_seconds` (default 10 days) and compaction.

```cql
SELECT * FROM lecture.sensor_readings WHERE device_id = 'thermostat-1';
```

Empty at QUORUM. Infra still has the tombstone file.

## Lab E — Read path in TRACE (application request, storage engine answers)

Insert a live row again, flush, then:

```cql
TRACING ON;
CONSISTENCY QUORUM;
SELECT * FROM lecture.sensor_readings WHERE device_id = 'thermostat-1';
```

Point at lines about bloom filter, sstable, memtable, merging. That is retrieval **inside** a replica. Coordinator lines are the cluster side (lab 05).

## Lab F — Extra LSM knobs to name (do not retune in class)

| Knob | Role |
| --- | --- |
| `durable_writes` on keyspace | If false, skip commitlog (dangerous; we leave true) |
| SizeTiered vs Leveled vs TimeWindow compaction | STCS = default lecture; LCS = many small tables; TWCS = TTL time series |
| `gc_grace_seconds` | How long tombstones must live for repair |
| Key cache / row cache | `nodetool info` — optional mention |

```powershell
docker exec cassandra-1 nodetool info
docker exec cassandra-1 nodetool compactionstats
```

## Board

```text
Commitlog = crash safety
Memtable  = latest writes, sorted
SSTable   = immutable flushed file
Compaction = merge LSM levels / buckets
Tombstone = delete is a write
Read      = merge memtable ⊕ SSTables by timestamp
```

Continue with [07-lightweight-transactions.md](07-lightweight-transactions.md).
