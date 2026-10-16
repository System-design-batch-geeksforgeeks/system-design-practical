# 00 — Windows prerequisites

Run later labs from `kafka/`. Stop Cassandra/Flink first if Docker RAM is tight.

## Docker

Engine 24+, Compose v2, WSL2, Docker memory **≥ 4 GB** (6 GB comfortable for ZK mode).

```powershell
docker version
docker compose version
```

## Ports

```powershell
netstat -ano | findstr "19092 19093 19094 2181 8090"
```

## Pull the night before

```powershell
docker pull apache/kafka:3.9.1
docker pull confluentinc/cp-zookeeper:7.7.1
docker pull confluentinc/cp-kafka:7.7.1
docker pull python:3.12-slim
docker pull provectuslabs/kafka-ui:v0.7.2
```

KRaft uses the Apache image. ZooKeeper mode uses Confluent images (still support ZK).

## PowerShell

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```
