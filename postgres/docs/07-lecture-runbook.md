# 07 — Lecture runbook

Pull images the night before.

## Track A — 90 minutes (replicas only)

| Min | What | Doc |
| --- | --- | --- |
| 0–12 | Up, `pg_stat_replication`, counts | 01 |
| 12–35 | WAL dir, LSN, insert, replica sees row | 02 |
| 35–55 | Stop primary, read replica, `pg_promote` | 03 |
| 55–70 | MVCC / vacuum from internals (talk + `xmax` aside) | internals |
| 70–90 | sql + replica Python/Java clients | 06 |

## Track B — 3 hours (replicas then Citus)

Session 1: 01–03, reset.  
Session 2: **Citus** 04–05, citus client, compare “one writer” vs “shards.”

## Day-before checklist

- [ ] `docker pull postgres:16` and `citusdata/citus:14.2.0`
- [ ] `cluster-up` + `load-schema` + `SELECT 1`
- [ ] `cluster-up-citus` once so the Citus image is cached
- [ ] `run-client sql` once (builds client image)

## Live-demo rules

1. Never run replica compose and Citus compose together.
2. After `pg_promote`, **reset** before Citus.
3. Never `reset-cluster` in the last 10 minutes.

## Break-glass

```powershell
.\scripts\reset-cluster.ps1
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
```
