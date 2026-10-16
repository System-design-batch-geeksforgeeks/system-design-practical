# 00 — Windows prerequisites

Do this **once** the day before class. Run later labs from the `redis/` directory.

## 1. Docker Desktop

Same as the Cassandra kit: Docker Desktop for Windows, **WSL 2**, Engine 24+, Compose v2.

```powershell
docker version
docker compose version
```

## 2. Memory

Replica + Sentinel needs **~2 GB** for Docker. Cluster (6 nodes) is still modest. If Cassandra is running, `cluster-down` it first.

## 3. Ports

```powershell
netstat -ano | findstr "6379 6380 6381 26379 7001"
```

## 4. Pull images the night before

```powershell
docker pull redis:7.4
docker pull python:3.12-slim
```

## 5. PowerShell scripts

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

## 6. Smoke test

```powershell
docker run --rm redis:7.4 redis-cli --version
```
