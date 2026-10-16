# 06 — Lecture runbook

Labs 00–05 are the source of truth. This page is timing.

Pull `redis:7.4` the night before.

## Track A — 90 minutes

| Min | What | Doc |
| --- | --- | --- |
| 0–10 | Why a primary is not a Cassandra node; start replica stack | 01 |
| 10–25 | Write/read replica, AOF folder, TTL | 02 |
| 25–50 | Sentinel overlay, stop redis-1, new primary | 03 |
| 50–70 | Clients: cache-aside + pub/sub vs streams | 05 |
| 70–90 | Optional Cluster slots **or** recap if RAM/time is tight | 04 |

Skip Cluster on a 16 GB laptop that already ran Cassandra in the morning unless you `reset` and have 10 minutes of idle compose.

## Track B — 3 hours

Session 1: labs 01–03 fully (including bringing old primary back as replica).  
Session 2: Cluster (04) then all three clients (05).

## Day-before checklist

- [ ] `docker pull redis:7.4` `python:3.12-slim`
- [ ] `.\scripts\cluster-up.ps1` then `load-data.ps1`
- [ ] `.\scripts\run-client.ps1 -Demo cache` once (builds the client image)
- [ ] If teaching Cluster: run `cluster-up-cluster.ps1` once, then reset

## Live-demo rules

1. Never `reset-cluster` in the last 10 minutes.
2. Say “Sentinel ≠ Cluster” *before* either overlay.
3. Do not start Cluster on top of the replica stack — the script downs it on purpose.

## If something breaks

| Failure | 30-second recovery |
| --- | --- |
| Replica not syncing | `docker logs redis-2 --tail 30` |
| Sentinel no failover | Wait 15s; quorum 2; `docker ps -a` |
| Cluster `not finished joining` | `reset-cluster` then `cluster-up-cluster` |
