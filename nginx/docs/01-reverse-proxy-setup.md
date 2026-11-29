# 01 — Reverse proxy in front of three apps

**Goal:** Prove Nginx is choosing a backend. Each app returns JSON `{"server":"app-N"}`.

**Time:** 10 minutes.

## Why three backends

Without different identities, round-robin looks like “the site works.” Direct ports exist so you can **bypass** the balancer:

| URL | What |
| --- | --- |
| http://localhost:18080/ | through Nginx |
| http://localhost:18081/ | app-1 only |
| http://localhost:18082/ | app-2 only |
| http://localhost:18083/ | app-3 only |
| http://localhost:18080/demo/ | live click demo |

## Start

```powershell
.\scripts\cluster-up.ps1
.\scripts\hit.ps1 -N 12
```

```bash
./scripts/cluster-up.sh
./scripts/hit.sh 12
```

You want a mix of `app-1`, `app-2`, `app-3` (equal weights, one worker process).

```powershell
docker exec nginx-lb nginx -T
```

Find `upstream lecture`. That block **is** the load balancer.

## Teaching correction

Nginx is not a Kubernetes Service and not a cloud NLB. It is a process that **proxies** each request to one `server` in `upstream`. The algorithm is a few lines in that block.
