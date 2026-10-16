# 02 — ZooKeeper-mode cluster

**Goal:** 3 ZK + 3 brokers. See `/brokers/ids` and `/controller` in zkCli.

**Time:** 15 minutes first boot.

**Reset KRaft first** (shared ports):

```powershell
.\scripts\reset-cluster.ps1
.\scripts\cluster-up-zookeeper.ps1
.\scripts\load-topics.ps1
```

## Metadata lives in ZooKeeper

```powershell
.\scripts\zk-cli.ps1
```

Then:

```text
ls /brokers/ids
get /controller
ls /brokers/topics
```

`/brokers/ids` should list 1, 2, 3. `/controller` JSON names which **broker** is the Kafka controller. That broker is still a Kafka process — ZK holds the ephemeral node.

## Kill the Kafka controller (not ZK)

Read `/controller`, then `docker stop` that `kafka-N`. Re-`get /controller` — the ephemeral node moves.

## Kill ZooKeeper (why KRaft exists)

```powershell
docker stop zookeeper-1 zookeeper-2 zookeeper-3
```

Try:

```powershell
docker exec kafka-1 kafka-topics --bootstrap-server kafka-1:9092 --list
```

Metadata requests fail or hang. **Message logs on the brokers are still on disk**, but the cluster cannot elect a controller or serve topic metadata without ZK. This is the operational reason KRaft exists.

Start ZK again (`docker start zookeeper-1 zookeeper-2 zookeeper-3`) and wait; do not leave class in this state.

## Honest limit

Three ZK containers on one host are not a production ensemble (no disk/NIC isolation).
