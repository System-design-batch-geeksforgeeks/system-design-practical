# Redis architecture cheat sheet

```text
Replica stack (default)
  clients --> redis-1 (primary, writes)
                |--async repl--> redis-2
                |--async repl--> redis-3

Sentinel overlay
  3 Sentinels vote; on primary death promote a replica.
  Still ONE writable primary. Not sharding.

Cluster
  16384 hash slots / 3 primaries / 3 replicas
  key -> CRC16 -> slot -> node
  -MOVED tells a dumb client where to go
```

```mermaid
flowchart LR
  app[App]
  app -->|SET GET| primary[redis-1 primary]
  primary -->|PSYNC| r2[redis-2]
  primary -->|PSYNC| r3[redis-3]
  s1[sentinel-1]
  s2[sentinel-2]
  s3[sentinel-3]
  s1 --- primary
  s2 --- primary
  s3 --- primary
```
