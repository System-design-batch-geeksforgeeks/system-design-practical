# ClickHouse architecture cheat sheet

```text
HTTP :8123 / native :9000
        |
        v
  Distributed (router, optional)
        |
        v
  ReplicatedMergeTree  shard 01 : ch-01 <-> ch-02
                       shard 02 : ch-03 <-> ch-04   (optional)
        |
        v
  MergeTree parts on disk (columns + marks)
        ^
        | replication log / DDL
  ClickHouse Keeper raft (3 nodes)
```

```mermaid
flowchart TB
  app[SQL_HTTP_Python]
  app --> dist[Distributed_events]
  dist --> local1[events_local_shard01]
  dist --> local2[events_local_shard02]
  local1 --> ch01[ch-01]
  local1 --> ch02[ch-02]
  local2 --> ch03[ch-03]
  local2 --> ch04[ch-04]
  ch01 --> keeper[Keeper_raft]
  ch02 --> keeper
```
