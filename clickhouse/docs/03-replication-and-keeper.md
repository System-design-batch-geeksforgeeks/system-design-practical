# 03 — Replication and Keeper

**Goal:** Insert on ch-01, read on ch-02. Stop a replica; Keeper is not the fact table.

**Time:** 20 minutes.

```sql
-- on ch-01
SELECT replica_name, is_leader, total_replicas, active_replicas, log_max_index, log_pointer
FROM system.replicas
WHERE table = 'events_local';
```

```powershell
.\scripts\run-client.ps1 -Demo replica
```

The Python client writes `replica-lab` on **ch-01** and polls **ch-02**. Replication is **asynchronous** (parts fetched over interserver HTTP).

## Kill a replica

```powershell
docker stop ch-02
```

Keep inserting on ch-01:

```sql
INSERT INTO lecture.events_local VALUES (now(), 'while-down', 7, 1);
SELECT count() FROM lecture.events_local WHERE city = 'while-down';
```

```powershell
docker start ch-02
Start-Sleep -Seconds 8
.\scripts\clickhouse-client.ps1 -Node 02
```

```sql
SELECT count() FROM lecture.events_local WHERE city = 'while-down';
```

## Keeper is coordination

```sql
SELECT name FROM system.zookeeper WHERE path = '/';
```

You should see ClickHouse’s ZK-style tree (`clickhouse`, etc.). **The 8000 event rows are not in Keeper.** Stop all three keepers and inserts to ReplicatedMergeTree become readonly / fail — that is why we run **three** Keepers (quorum 2). Do not leave class with keepers down:

```powershell
docker start keeper-1 keeper-2 keeper-3
```

Honest limit: `docker stop` is a clean process death.
