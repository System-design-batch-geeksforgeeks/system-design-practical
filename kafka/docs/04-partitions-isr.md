# 04 — Partitions, leaders, ISR

**Goal:** RF=3, six partitions, ISR shrinks when a broker dies.

Works on **either** stack after `load-topics`.

```powershell
# KRaft:
docker exec kafka-1 /opt/kafka/bin/kafka-topics.sh --bootstrap-server kafka-1:9092 --describe --topic lecture-events

# ZooKeeper mode:
docker exec kafka-1 kafka-topics --bootstrap-server kafka-1:9092 --describe --topic lecture-events
```

Each partition line has a **Leader**, **Replicas**, and **ISR**. With RF=3 on three brokers, replicas are 1,2,3 and ISR should match until someone dies.

```powershell
docker stop kafka-3
Start-Sleep -Seconds 20
```

Describe again: ISR should drop broker 3. Produce still works (`min.insync.replicas` is 1 for the user topic by default unless you set it; `__consumer_offsets` uses 2). Say: **the leader is per partition**, not per cluster. The cluster controller is a different job (lab 01/02).

```powershell
docker start kafka-3
```

Wait, describe: ISR expands again (replica fetch caught up).

Log dirs (open in Explorer):

- KRaft: `kafka\data\kraft\kafka-1`
- ZK mode: `kafka\data\zk\kafka-1`

Those directories are the **commit log** (segment files), not ZK znodes.
