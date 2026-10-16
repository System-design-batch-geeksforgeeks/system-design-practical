# 01 — KRaft three-broker cluster

**Goal:** Three combined broker+controller nodes, no ZooKeeper, metadata quorum healthy.

**Time:** 10 minutes waiting, 10 minutes talking.

## Why this is the default path

Apache Kafka moved cluster metadata from ZooKeeper into Kafka itself (**KRaft** = Kafka Raft). Each container here has `process.roles=broker,controller`. There is still a **controller**, but it is a Kafka node, not a ZK client.

## Start

```powershell
.\scripts\cluster-up-kraft.ps1
```

This downs any ZooKeeper-mode stack first (same host ports).

```powershell
.\scripts\load-topics.ps1
.\scripts\cluster-status.ps1
```

You want `kafka-metadata-quorum.sh describe --status` to show three voters and one **Leader**.

```powershell
docker exec kafka-1 /opt/kafka/bin/kafka-metadata-quorum.sh --bootstrap-server kafka-1:9092 describe --status
docker ps --format "{{.Names}}"
```

`docker ps` must **not** list `zookeeper-*`.

## Kill the active controller

Note the Leader NodeId from `describe --status`. If it is 1:

```powershell
docker stop kafka-1
Start-Sleep -Seconds 15
docker exec kafka-2 /opt/kafka/bin/kafka-metadata-quorum.sh --bootstrap-server kafka-2:9092 describe --status
```

Another voter becomes Leader. Start kafka-1 again; it rejoins as follower.

## Honest limit

Controller failover is a process stop on one Docker network, not a lost rack.
