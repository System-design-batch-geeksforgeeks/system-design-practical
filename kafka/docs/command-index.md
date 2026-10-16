# Command index

Run from **`kafka/`**. `Set-ExecutionPolicy -Scope Process Bypass` once per window.

## Lifecycle

```powershell
.\scripts\cluster-up-kraft.ps1
.\scripts\cluster-up-zookeeper.ps1
.\scripts\load-topics.ps1
.\scripts\cluster-status.ps1
.\scripts\ui-up.ps1
.\scripts\zk-cli.ps1
.\scripts\cluster-down.ps1
.\scripts\reset-cluster.ps1
```

## KRaft

```powershell
docker exec kafka-1 /opt/kafka/bin/kafka-metadata-quorum.sh --bootstrap-server kafka-1:9092 describe --status
docker exec kafka-1 /opt/kafka/bin/kafka-topics.sh --bootstrap-server kafka-1:9092 --describe --topic lecture-events
docker stop kafka-3
```

## ZooKeeper mode

```powershell
docker exec zookeeper-1 zookeeper-shell zookeeper-1:2181 ls /brokers/ids
docker exec kafka-1 kafka-topics --bootstrap-server kafka-1:9092 --describe --topic lecture-events
docker stop zookeeper-1 zookeeper-2 zookeeper-3
```

## Clients

Python (default):

```powershell
.\scripts\run-client.ps1 -Demo admin
.\scripts\run-client.ps1 -Demo producer
.\scripts\run-client.ps1 -Demo consumer
.\scripts\run-client.ps1 -Demo keyed
.\scripts\run-client.ps1 -Demo group
.\scripts\run-client.ps1 -Demo acks
.\scripts\run-client.ps1 -Demo commit
```

Java (`kafka-clients`):

```powershell
.\scripts\run-client.ps1 -Demo admin -Lang java
.\scripts\run-client.ps1 -Demo producer -Lang java
.\scripts\run-client.ps1 -Demo consumer -Lang java
.\scripts\run-client.ps1 -Demo keyed -Lang java
```
