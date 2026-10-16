# 07 — Lecture runbook

Pull images the night before. Pick **one** control plane for Track A.

## Track A — 90 minutes (KRaft default)

| Min | What | Doc |
| --- | --- | --- |
| 0–12 | KRaft up, no ZK, quorum describe | 01 |
| 12–28 | Topic describe, stop kafka-3, ISR | 04 |
| 28–50 | keyed + group clients | 05–06 |
| 50–70 | acks + commit | 06 |
| 70–90 | Slides-only ZK history **or** optional ZK stack if RAM | 03 |

## Track B — 3 hours

Session 1: KRaft + data plane + clients.  
Session 2: `reset-cluster`, ZooKeeper labs 02, kill ZK, compare sheet 03, same clients again.

## Day-before

- [ ] Pull Apache Kafka, cp-zookeeper, cp-kafka, python
- [ ] `cluster-up-kraft` + `load-topics` + `run-client keyed`
- [ ] Once: `reset` + `cluster-up-zookeeper` so first ZK boot is not in front of students

## Live-demo rules

1. Never start both compose files.
2. After killing ZK, start it again before the break.
3. `acks=all` with a broker down can hang — have a 15s timeout talking point, then start the broker.

## Break-glass

| Failure | Recovery |
| --- | --- |
| Brokers never list topics | RAM; `docker logs kafka-1 --tail 50`; reset |
| ZK myid errors | `reset-cluster` (wipe `data/zk`) |
| Port already allocated | Other kit or leftover Kafka — `cluster-down` |
