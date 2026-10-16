# 06 — Client usage (same on ZK and KRaft)

Full developer walkthroughs (create topic, publish, poll, Java + Python): [developer-guide.md](developer-guide.md).

**Goal:** Four concept demos plus optional Admin/Producer/Consumer walkthroughs.

```powershell
.\scripts\run-client.ps1 -Demo keyed
.\scripts\run-client.ps1 -Demo group
.\scripts\run-client.ps1 -Demo acks
.\scripts\run-client.ps1 -Demo commit
.\scripts\run-client.ps1 -Demo admin
.\scripts\run-client.ps1 -Demo producer
.\scripts\run-client.ps1 -Demo consumer
.\scripts\run-client.ps1 -Demo producer -Lang java
```

| Demo | What the app proves |
| --- | --- |
| `keyed` | Hash of key → partition; `user-alice` sticks |
| `group` | One `group_id`, two workers, split partitions |
| `acks` | `acks=1` vs `acks=all` — durability vs latency |
| `commit` | Skip `commit()` → redelivery; offsets are server-side |

Bootstrap inside Docker is always `kafka-1:9092,kafka-2:9092,kafka-3:9092`. From the Windows host it would be `localhost:19092,...` (PLAINTEXT_HOST). Lecture clients stay on the compose network like the Cassandra kit.

Say once: **you cannot tell ZK from KRaft by reading these Python files.**
