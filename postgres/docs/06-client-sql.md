# 06 — Clients (Python + Java)

**Goal:** Same SQL over the Postgres wire protocol. Host inside Docker: `pg-primary` or `pg-coordinator`. Host from Windows: `localhost:15432`. User `lecture` / `lecture`.

```powershell
.\scripts\run-client.ps1 -Demo sql
.\scripts\run-client.ps1 -Demo sql -Lang java
.\scripts\run-client.ps1 -Demo replica      # streaming stack only
.\scripts\run-client.ps1 -Demo citus        # Citus stack only
```

| Demo | What you get back |
| --- | --- |
| sql | `INSERT ... RETURNING id, at` then a `SELECT` of recent rows |
| replica | primary write; replica `pg_is_in_recovery=t` and the row; replica write **rejected** |
| citus | `citus_version`, worker list, shard ids, `GROUP BY city` |

JDBC URL: `jdbc:postgresql://pg-primary:5432/lecture` (or `pg-coordinator` on the Citus compose).

There is no Cassandra token-aware policy and no Kafka `RecordMetadata.offset`. The receipt is SQL: `RETURNING`, `rowcount`, or an error (`cannot execute INSERT in a read-only transaction` on a standby).
