# 05 — Passive health: max_fails, fail_timeout, backup

**Goal:** OSS Nginx does **not** probe `/health` on a timer. It notices **failed proxy attempts**.

NGINX Plus has active health checks. We do not pretend.

```powershell
.\scripts\switch-algo.ps1 -Algo backup
```

```bash
./scripts/switch-algo.sh backup
```

app-3 is `backup` — idle while app-1 and app-2 work.

```powershell
.\scripts\hit.ps1 -N 8
docker stop nginx-app-1
.\scripts\hit.ps1 -N 8
docker stop nginx-app-2
.\scripts\hit.ps1 -N 8
```

```bash
./scripts/hit.sh 8
docker stop nginx-app-1
./scripts/hit.sh 8
docker stop nginx-app-2
./scripts/hit.sh 8
```

After both primaries fail, hits should land on **app-3**. `max_fails=1 fail_timeout=20s` marks a peer down after a connect/error.

```powershell
docker start nginx-app-1
docker start nginx-app-2
```

Wait fail_timeout; traffic returns to primaries; backup goes idle.

`proxy_next_upstream` in the server block is why a 502 on one peer retries another **in the same request**.
