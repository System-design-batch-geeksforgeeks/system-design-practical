# 08 — Application developer view

Apps behind a reverse proxy must not assume they own the client TCP connection.

```powershell
.\scripts\cluster-up.ps1
.\scripts\run-client.ps1 -Demo hit
.\scripts\run-client.ps1 -Demo hit -Lang java
```

```bash
./scripts/cluster-up.sh
./scripts/run-client.sh hit
./scripts/run-client.sh hit java
```

| Header Nginx sets | Why the app cares |
| --- | --- |
| `X-Forwarded-For` / `X-Real-IP` | Access logs, rate limits, geo — `$remote_addr` is Nginx, not the browser |
| `Host` | Virtual hosts / generated URLs |
| (not set) `Connection: close` vs keepalive | `proxy_http_version 1.1` + `upstream keepalive` (not enabled here) |

Session: if you store session **in process memory** on app-1, round-robin will look randomly logged-out. Fix with a shared store (Redis kit) or affinity (`hash` / `ip_hash` — fragile). Do not teach ip_hash as the production session strategy.

Retries: `proxy_next_upstream` may **replay GET**. POST is unsafe to retry unless idempotent.

Health: `/health` on the app is for **you** and for Plus/active checkers. OSS `max_fails` uses proxy errors, not that URL, unless you add a separate checker (we do not).
