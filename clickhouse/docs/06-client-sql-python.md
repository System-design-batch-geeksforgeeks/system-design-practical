# 06 — Client usage (HTTP SQL + Python)

**Goal:** The app speaks SQL over HTTP. Batch inserts. Aggregation. Replica read.

**Time:** 20 minutes.

Host (no Python needed):

```powershell
curl "http://localhost:8123/?query=SELECT+city,+count()+FROM+lecture.events+GROUP+BY+city+FORMAT+Pretty"
```

Native protocol on the host is **9100** (mapped from container 9000), not 9000.

```powershell
.\scripts\run-client.ps1 -Demo aggregate
.\scripts\run-client.ps1 -Demo replica
.\scripts\run-client.ps1 -Demo batch
```

| Demo | What the app proves |
| --- | --- |
| `aggregate` | `GROUP BY` + `EXPLAIN` on `PREWHERE city` |
| `replica` | write ch-01, read ch-02 |
| `batch` | columnar block insert vs single-row INSERT loop |

The Python driver is `clickhouse-connect` (HTTP). It does **not** choose a shard the way a Cassandra token-aware driver chooses a replica for a partition key — unless you build that yourself. Usually you query the **Distributed** table or a load-balanced HTTP endpoint.

Say once: **this is not Redis cache-aside and not a Kafka producer.**
