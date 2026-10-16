# 00 — Windows prerequisites

Do this **once** the day before class. Run later labs from the `clickhouse/` directory. Stop Cassandra/Kafka first if Docker RAM is tight.

## 1. Docker Desktop

Engine 24+, Compose v2, WSL2. Docker memory **≥ 4 GB** (6 GB for the 2×2 overlay).

```powershell
docker version
docker compose version
```

## 2. Ports

```powershell
netstat -ano | findstr "8123 8124 9100 9181"
```

## 3. Pull the night before

```powershell
docker pull clickhouse/clickhouse-server:24.8
docker pull clickhouse/clickhouse-keeper:24.8
docker pull python:3.12-slim
```

## 4. PowerShell

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```
