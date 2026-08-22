# 09 — Lecture runbook

Use this as the **day-of** script. Labs 00–08 are the source of truth for commands; this page is timing, talking points, and failure fallbacks.

Cluster must already be **pulled** (`docker pull cassandra:5.0`) on the lecture PC.

---

## Track A — 90 minutes (one session)

| Min | What | Doc | On screen |
| --- | --- | --- | --- |
| 0–8 | Why 3 containers = real cluster; start compose if not up | 01 | `nodetool status` → 3× UN |
| 8–20 | Gossip, seeds ≠ leaders, stop node 3, DN, QUORUM vs ALL | 02 | `gossipinfo` + `docker stop` |
| 20–35 | Murmur3, ring, vnodes, `getendpoints`, `token()` | 03 | `nodetool ring` + Python token demo |
| 35–48 | RF, SimpleStrategy, “RF=3 on 3 nodes = copy everywhere”; NTS in slides only unless overlay is up | 04 A–B | `DESCRIBE KEYSPACE` |
| 48–62 | Coordinator, `TRACING ON` write+read | 05 | cqlsh trace table |
| 62–80 | Flush, Explorer SSTables, second flush, compact, tombstone | 06 | `data\node1\...` + `sstabledump` |
| 80–90 | LWT: not Raft leader; TRACE Paxos; one race | 07 A–B, E | `[applied]` + trace |

Skip: multi-DC, DEBUG gossiper, `system.paxos`, RF alter+rebuild.

---

## Track B — 3 hours (two sessions of 90)

### Session 1 — Cluster mechanics

| Min | Topic |
| --- | --- |
| 0–15 | Prerequisites recap, compose architecture, `cluster-up` already done |
| 15–45 | Gossip + kill node + hints + QUORUM (full lab 02) |
| 45–80 | Hashing, vnodes, Python tokens, RF=1 forwarding preview |
| 80–90 | Q&A / buffer (bootstrap always overruns) |

### Session 2 — Storage, routing, LWT

| Min | Topic |
| --- | --- |
| 0–10 | Recap ring + coordinator picture |
| 10–30 | Tracing + token-aware vs round-robin (lab 05) |
| 30–65 | Full LSM lab 06 (Explorer is slow on a projector — zoom the folder) |
| 65–85 | LWT labs 07 A–E, logs if DEBUG shows anything |
| 85–90 | Recap lab 08 in 5 minutes |

Optional extra 20 minutes at the end of session 1 or 2: **multi-DC overlay** (lab 04C) if RAM allows. Do not start it for the first time in front of students; pre-warm the night before.

---

## Day-before checklist

- [ ] Docker Desktop memory ≥ 6 GB  
- [ ] `docker pull cassandra:5.0` and `python:3.12-slim`  
- [ ] `.\scripts\reset-cluster.ps1` then `.\scripts\cluster-up.ps1` then `.\scripts\load-schema.ps1`  
- [ ] Confirm `nodetool status` = 3 UN  
- [ ] `.\scripts\run-client.ps1 -Demo token` works once (builds the client image)  
- [ ] File Explorer shortcut to `.\data\node1\data`  
- [ ] Terminal 1 = control, Terminal 2 = cqlsh, Terminal 3 = logs  
- [ ] If you will demo NTS: run `cluster-up-multidc.ps1` once, then stop dc2, know it works  

Leave the cluster **up** overnight if the machine is dedicated; otherwise `cluster-down` (keeps `.\data`) and `cluster-up` in the morning (~1–2 minutes, no bootstrap stream).

---

## Live-demo rules

1. **Never** `reset-cluster` in the last 15 minutes of class.  
2. If a node is `DN` from a previous demo, `docker start cassandra-3` and wait — do not explain LSM on a broken ring.  
3. `TRACING ON` only for the query you are discussing; turn it **off** so sample data inserts stay quiet.  
4. Gossip TRACE/DEBUG: 10 seconds maximum.  
5. Say the LWT sentence **before** the demo: “proposer, not elected leader.”

---

## If something breaks in front of people

| Failure | 30-second recovery |
| --- | --- |
| Compose unhealthy | `docker ps -a`, `docker logs cassandra-2 --tail 40`. RAM? |
| Split brain / wrong token count | Apologize, `.\scripts\reset-cluster.ps1`, restart; use architecture cheat sheet while it boots |
| `cqlsh` connection refused | Node still joining; talk over `docker logs cassandra-1` JOINING lines |
| No SSTables in Explorer | You forgot `nodetool flush`; that *is* the LSM lesson |
| Client demo build fails | Skip Python; `SELECT token(username)` + `getendpoints` is enough |
| LWT race returns 2 winners | Cluster not RF=3 healthy; `nodetool status`; do the demo serially in two cqlsh instead |
| Projector cannot read `nodetool ring` | Increase font; or screenshot from rehearsal |

---

## Suggested board (leave up all day)

```text
Dynamo:  consistent hash | gossip membership | hinted handoff | tunable CL
Local:   LSM = commitlog + memtable + SSTables + compaction

Client → coordinator → replica set
LWT = Paxos on that replica set (majority), multi-proposer
```

---

## After class

```powershell
.\scripts\cluster-down.ps1
```

If students will reuse the machine tomorrow, keep `.\data`. If it is a shared lab PC:

```powershell
.\scripts\reset-cluster.ps1
docker image prune -f
```
