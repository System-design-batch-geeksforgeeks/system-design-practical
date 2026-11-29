# 00 — Windows prerequisites

Do this **once** the day before class. Run later labs from the `postgres/` directory. Stop Cassandra/Kafka first if Docker RAM is tight.

## 1. Docker Desktop

Engine 24+, Compose v2, WSL2. Docker memory **≥ 3 GB** (4 GB if you will also pull the Citus image).

```powershell
docker version
docker compose version
```

## 2. Ports

Host **15432–15434** (not 5432, so a leftover local Postgres does not collide).

```powershell
netstat -ano | findstr "15432 15433 15434"
```

## 3. Pull the night before

```powershell
docker pull postgres:16
docker pull citusdata/citus:14.2.0
docker pull python:3.12-slim
```

## 4. PowerShell

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

Streaming replicas and Citus are **exclusive**. Never start both compose files.
