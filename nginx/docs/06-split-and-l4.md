# 06 — Canary (`split_clients`) and Layer 4 (`stream`)

## A/B split (still HTTP / layer 7)

```powershell
.\scripts\switch-algo.ps1 -Algo split
.\scripts\hit.ps1 -N 20
```

```bash
./scripts/switch-algo.sh split
./scripts/hit.sh 20
```

`split_clients` picks an **upstream name** (`main` vs `canary`). It is not `least_conn`. Use `${remote_addr}${msec}` in this kit so one laptop still shows ~80/20. A production canary often hashes a cookie so a user is stable.

## TCP load balancing (layer 4)

```powershell
.\scripts\switch-algo.ps1 -Algo stream
curl.exe http://localhost:18080/
curl.exe http://localhost:18090/
```

```bash
./scripts/switch-algo.sh stream
curl -s http://localhost:18080/; echo
curl -s http://localhost:18090/; echo
```

`:18090` is `stream { listen 9090; proxy_pass lecture_tcp; }`. Nginx does **not** read the HTTP URL on that port. It copies bytes. The backend still speaks HTTP, so curl works — the routing decision did not use `Host` or `/api`.

Say this out loud: **L7 can route on headers and paths. L4 cannot.**
