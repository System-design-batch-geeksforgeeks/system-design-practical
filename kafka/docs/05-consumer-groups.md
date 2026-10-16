# 05 — Consumer groups

**Goal:** Two workers in one group split partitions.

```powershell
.\scripts\run-client.ps1 -Demo group
```

You should see `worker-a` and `worker-b` print different partitions. That is **competing consumers**. A second group with a different `group_id` would see the **same** messages again (fan-out across groups).

Admin view (KRaft):

```powershell
docker exec kafka-1 /opt/kafka/bin/kafka-consumer-groups.sh --bootstrap-server kafka-1:9092 --list
docker exec kafka-1 /opt/kafka/bin/kafka-consumer-groups.sh --bootstrap-server kafka-1:9092 --describe --group lecture-packers
```

ZooKeeper mode: `kafka-consumer-groups` on PATH inside `cp-kafka`.

Kill a worker in a longer demo: remaining member gets more partitions after rebalance (`GROUP_INITIAL_REBALANCE_DELAY_MS` is 0 in this compose so class is not waiting a minute).
