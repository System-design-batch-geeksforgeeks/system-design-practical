# 02 — MergeTree parts and ORDER BY

**Goal:** See parts on disk. `ORDER BY (city, event_time)` is the primary index.

**Time:** 15 minutes.

```sql
SELECT table, name, rows, bytes_on_disk, format
FROM system.parts
WHERE database = 'lecture' AND active
ORDER BY table, name;
```

On the host, open:

```text
clickhouse\data\ch-01\store\
```

(UUID folders under `store/` hold MergeTree parts — `counts.txt`, column `.bin` / `.mrk` files.) That is a **column store**: `metric` is not sitting next to `city` in a row file the way a heap table would.

```sql
SELECT
    name,
    type,
    compression_codec,
    data_uncompressed_bytes,
    data_compressed_bytes
FROM system.columns
WHERE database = 'lecture' AND table = 'events_local';
```

Compressed vs uncompressed is the OLAP pitch.

## ORDER BY is not “sort the result”

```sql
EXPLAIN indexes = 1
SELECT count()
FROM lecture.events_local
PREWHERE city = 'delhi';
```

You should see the primary key / granule skip for `city`. `ORDER BY` in MergeTree is **how granules are arranged on disk**. `ORDER BY` in a `SELECT` is a different clause.

`index_granularity = 8192` means one mark per 8192 rows (sparse). This is not a B-tree secondary index like InnoDB.

```sql
SELECT city, min(event_time), max(event_time), count()
FROM lecture.events_local
GROUP BY city
ORDER BY city;
```
