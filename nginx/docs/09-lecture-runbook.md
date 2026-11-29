# 09 — Lecture runbook

Pull images the night before. Browser on the projector: http://localhost:18080/demo/

## Track A — 90 minutes (OSS only)

| Min | What | Doc |
| --- | --- | --- |
| 0–12 | Up, direct :18081 vs :18080, hit 12 | 01 |
| 12–28 | switch-algo weighted; nginx -T; reload | 02 |
| 28–45 | least_conn + slow | 03 |
| 45–60 | ip_hash (all sticky) then hash alice/bob | 04 |
| 60–75 | stop app-1/2, backup | 05 |
| 75–90 | Python/Java hit client; session talk | 08 |

Skip OpenResty if time is tight. Mention: custom = Lua, not a checkbox in OSS.

## Track B — 3 hours

Session 1: 01–05 fully, demo.html on the projector while switching algos.  
Session 2: split + stream (06), OpenResty custom (07), internals walk through WRR math on the whiteboard.

## Day-before checklist

- [ ] `docker pull nginx:1.27-alpine` and OpenResty alpine tag
- [ ] `cluster-up` + `hit` + open `/demo/`
- [ ] `switch-algo weighted` + `hit` once
- [ ] `cluster-up-openresty` once so the image is cached

## Live-demo rules

1. `worker_processes 1` is on purpose — do not “fix” it to auto mid-class.
2. After `docker stop` a backend, wait a second before `hit` so max_fails can trip.
3. Never run OSS compose and OpenResty compose together.
4. Restore with `reset-cluster` if `nginx -t` fails in front of students.

## Break-glass

```powershell
.\scripts\reset-cluster.ps1
.\scripts\cluster-up.ps1
.\scripts\hit.ps1
```

```bash
./scripts/reset-cluster.sh
./scripts/cluster-up.sh
./scripts/hit.sh
```

Timed commands for Track A (bash). PowerShell is the same names with `.ps1` (`-Algo` / `-Demo` / `-N`).

```bash
./scripts/cluster-up.sh
./scripts/hit.sh 12
curl -s http://localhost:18081/; echo
./scripts/switch-algo.sh weighted && ./scripts/hit.sh 20
./scripts/switch-algo.sh leastconn
./scripts/run-client.sh leastconn
./scripts/switch-algo.sh iphash && ./scripts/hit.sh 12
./scripts/switch-algo.sh hash
./scripts/run-client.sh hash
./scripts/switch-algo.sh backup
docker stop nginx-app-1 nginx-app-2
./scripts/hit.sh 8
docker start nginx-app-1 nginx-app-2
./scripts/run-client.sh hit
./scripts/run-client.sh hit java
```

Track B extras:

```bash
./scripts/switch-algo.sh split && ./scripts/hit.sh 20
./scripts/switch-algo.sh stream
curl -s http://localhost:18090/; echo
./scripts/cluster-up-openresty.sh
./scripts/run-client.sh custom
```
