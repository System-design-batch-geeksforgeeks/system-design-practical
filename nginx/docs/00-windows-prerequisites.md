# 00 — Windows prerequisites

Do this **once** the day before class. Run later labs from the `nginx/` directory.

## 1. Docker Desktop

Engine 24+, Compose v2. Docker memory **≥ 2 GB** (this kit is light).

```powershell
docker version
docker compose version
```

## 2. Ports

**18080** (Nginx), **18081–18083** (direct backends), **18090** (TCP/stream lab).

```powershell
netstat -ano | findstr "18080 18081 18082 18083 18090"
```

## 3. Pull the night before

```powershell
docker pull nginx:1.27-alpine
docker pull openresty/openresty:1.27.1.2-0-alpine
docker pull python:3.12-alpine
```

Build the backend once: `docker compose build app-1`

## 4. PowerShell

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

OSS Nginx and OpenResty are **exclusive** (same host ports).
