# 07 — Lecture runbook

Pull images the night before.

## Track A — 90 minutes (1-shard)

| Min | What | Doc |
| --- | --- | --- |
| 0–12 | Up, clusters, ping | 01 |
| 12–30 | Parts, store/ folder, ORDER BY / PREWHERE | 02 |
| 30–55 | Replica client, stop ch-02, catch-up | 03 |
| 55–70 | Distributed vs local; skip 2×2 | 04 |
| 70–80 | ALTER DELETE / mutations | 05 |
| 80–90 | aggregate + batch clients | 06 |

## Track B — 3 hours

Session 1: 01–03 fully, including Keeper-down readonly aside.  
Session 2: reset + **sharded** 04, mutations, all three Python demos.

## Day-before checklist

- [ ] `docker pull` server + keeper + python
- [ ] `cluster-up` + `load-schema` + `SELECT 1`
- [ ] `run-client aggregate` once (builds client image)
- [ ] If teaching 2×2: `cluster-up-sharded` once on the lecture PC

## Live-demo rules

1. Never `reset-cluster` in the last 10 minutes.
2. After stopping Keepers, start them before the break.
3. Do not start the 1-shard and 2-shard compose files together.

## Break-glass

| Failure | Recovery |
| --- | --- |
| Readonly tables | Keepers; `docker logs keeper-1 --tail 30` |
| `ON CLUSTER` timeout | All CH nodes up; wait-healthy |
| Parts missing on ch-02 | Wait; `SYSTEM SYNC REPLICA lecture.events_local` |
| OOM | Lower other kits; sharded needs more RAM |
