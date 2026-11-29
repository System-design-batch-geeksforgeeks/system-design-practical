# PostgreSQL architecture cheat sheet

## Streaming replicas (default stack)

```text
App SQL :15432
     |
     v
 pg-primary  (heap + WAL)  ----walsender---->  pg-replica-1  redo + hot standby :15433
                              \--------------->  pg-replica-2                 :15434
```

One writer. Replicas replay WAL. Promote with `pg_promote()`.

## Citus (exclusive stack)

```text
App SQL :15432
     |
     v
 pg-coordinator  (metadata pg_dist_*, planner)
     | hash(user_id) / scatter-gather
     +------> pg-worker-1  shards of events + copy of cities
     +------> pg-worker-2  shards of events + copy of cities
```

```mermaid
flowchart TB
  app[SQL_psycopg_JDBC]
  app --> coord[pg_coordinator]
  coord --> w1[pg_worker_1]
  coord --> w2[pg_worker_2]
  coord -. metadata .-> catalog[pg_dist_shard]
```

## Teaching correction

**Streaming replication is not sharding.** **Citus is not Patroni.** **CockroachDB is not PostgreSQL.**
