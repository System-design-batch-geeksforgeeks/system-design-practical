# 05 — Lecture runbook

Pull `flink:1.20.1-java17` the night before.

## Track A — 90 minutes

| Min | What | Doc |
| --- | --- | --- |
| 0–15 | UI, 2 TMs, slots | 01 |
| 15–35 | WordCount + windows SQL | 02 |
| 35–65 | Checkpoints folder, stop TM-1 | 03 |
| 65–90 | Watermarks SQL + recap | 04 |

## Day-before

- [ ] `cluster-up` once, WordCount once, confirm UI
- [ ] Confirm `data\checkpoints` appears after windows SQL

## Break-glass

| Failure | Recovery |
| --- | --- |
| UI empty TMs | `docker logs flink-taskmanager-1` — `jobmanager.rpc.address` must be `jobmanager` |
| Port 8081 | Another Flink/Jenkins mix-up — Jenkins is 8082 |
| SQL client exits | INSERT job may still run — `list-jobs` / UI |
