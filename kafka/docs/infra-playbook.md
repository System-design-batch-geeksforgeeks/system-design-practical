# Infra playbook — Kafka (perspective 2)

This is **how the cluster is stood up and poked**. Internals (perspective 1) explain *why* these commands look the way they do. Developers (perspective 3) should not need this page to ship a producer.

Numbered labs **01–05** are the live infra track. This page is the operator cheat sheet: inspect logs, metadata, fail processes, recover.

## Bring-up (pick one control plane)

```powershell
.\scripts\cluster-up-kraft.ps1          # no ZooKeeper
# or
.\scripts\reset-cluster.ps1
.\scripts\cluster-up-zookeeper.ps1      # 3 ZK + 3 brokers
.\scripts\load-topics.ps1
.\scripts\cluster-status.ps1
```

Never both. Ports 19092–19094 collide on purpose.

## Inspect metadata

KRaft:

```powershell
docker exec kafka-1 /opt/kafka/bin/kafka-metadata-quorum.sh --bootstrap-server kafka-1:9092 describe --status
docker exec kafka-1 /opt/kafka/bin/kafka-topics.sh --bootstrap-server kafka-1:9092 --describe --topic lecture-events
docker exec kafka-1 /opt/kafka/bin/kafka-log-dirs.sh --bootstrap-server kafka-1:9092 --describe --topic-list lecture-events
```

ZooKeeper:

```powershell
docker exec zookeeper-1 zookeeper-shell zookeeper-1:2181 ls /brokers/ids
docker exec zookeeper-1 zookeeper-shell zookeeper-1:2181 get /controller
docker exec kafka-1 kafka-topics --bootstrap-server kafka-1:9092 --describe --topic lecture-events
```

On disk (Explorer / `ls`):

- KRaft: `kafka\data\kraft\kafka-1`
- ZK brokers: `kafka\data\zk\kafka-1`
- ZK data: `kafka\data\zk\zk-1`

Look for `lecture-events-N` directories, `.log` / `.index` files after you produce.

## Play: ISR shrink

```powershell
docker stop kafka-3
# wait ~15s, describe topic — ISR should drop broker 3
docker start kafka-3
```

## Play: controller / quorum

KRaft: stop the current metadata leader (from `describe --status`), wait, describe again.  
ZK: `get /controller`, stop that `kafka-N`, `get /controller` again. Then (carefully) stop all ZK nodes to show metadata death — **start them again**.

## Play: consumer group as an operator

```powershell
# KRaft:
docker exec kafka-1 /opt/kafka/bin/kafka-consumer-groups.sh --bootstrap-server kafka-1:9092 --list
docker exec kafka-1 /opt/kafka/bin/kafka-consumer-groups.sh --bootstrap-server kafka-1:9092 --describe --group lecture-packers
```

Lag = HW − committed offset. That is an infra number; the app only sees `poll()`.

## Create a topic from the CLI (still infra)

Developers can also do this via `AdminClient` (perspective 3). Operators:

```powershell
docker exec kafka-1 /opt/kafka/bin/kafka-topics.sh --bootstrap-server kafka-1:9092 `
  --create --topic lecture-dev --partitions 3 --replication-factor 3
```

(ZK mode: `kafka-topics` on PATH inside `cp-kafka`.)

## UI

```powershell
.\scripts\ui-up.ps1
```

http://localhost:8090 — topics, messages, consumer groups. Honest limit: it is a viewer, not the control plane.

## Recover

| Symptom | Action |
| --- | --- |
| Brokers never list topics | RAM; `docker logs kafka-1 --tail 50`; reset |
| Port in use | leftover Kafka/KRaft — `cluster-down` |
| Split after mixing compose files | `reset-cluster` |
