# Nginx lecture kit (reverse proxy / load balancer)

Parent index: [../README.md](../README.md). Run commands from **this `nginx/` directory**.

One Nginx process and **three tiny JSON apps**. You prove load-balancing algorithms by **swapping config and reloading**, then reading `{"server":"app-N"}`. **OpenResty** (exclusive) is the custom Lua balancer. What is *not* in OSS: active health checks, `least_time`, the Plus dashboard.

## Three perspectives

1. **Internals** — workers, peer struct, smooth WRR, least_conn counters, hash/Ketama, Lua `set_current_peer`: [docs/internals-in-depth.md](docs/internals-in-depth.md)
2. **Infra** — compose, `switch-algo`, stop a backend, L4 stream: labs 01–07 and [docs/infra-playbook.md](docs/infra-playbook.md)
3. **Developer** — HTTP through the VIP, headers, sessions: [docs/developer-guide.md](docs/developer-guide.md)

## What you can prove live vs what you only explain

| Topic | Live evidence | Honest limit |
| --- | --- | --- |
| Reverse proxy | :18080 vs direct :18081 | One kernel |
| Round-robin / weights | `switch-algo` + `hit` counts | `worker_processes 1` on purpose |
| least_conn | `/slow` holds conns | Not Plus `least_time` |
| ip_hash | all hits one backend | One laptop = one IP |
| hash $arg_user | alice vs bob stick | Tiny keyspace |
| Passive failover / backup | `docker stop` app-1/2 | Not active health checks |
| Canary split_clients | ~80/20 | Hash includes msec so one IP still splits |
| L4 stream | :18090 | Still the same three HTTP apps |
| Custom algorithm | OpenResty `X-User-Id % 3` | Not `nginx:alpine` |
| Plus / Maglev / Anycast | — | **Explain only** |

## Hardware

Docker **~1 GB**. Browser **http://localhost:18080/demo/**

## Quick start — OSS algorithms

```powershell
cd nginx
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\cluster-up.ps1
.\scripts\hit.ps1 -N 12
.\scripts\switch-algo.ps1 -Algo weighted
.\scripts\hit.ps1 -N 20
```

```bash
chmod +x scripts/*.sh
./scripts/cluster-up.sh
./scripts/hit.sh 12
./scripts/switch-algo.sh weighted
./scripts/hit.sh 20
```

## Quick start — custom Lua (exclusive)

```powershell
.\scripts\cluster-up-openresty.ps1
.\scripts\run-client.ps1 -Demo custom
```

```bash
./scripts/cluster-up-openresty.sh
./scripts/run-client.sh custom
```

## Lecture path

1. [docs/00-windows-prerequisites.md](docs/00-windows-prerequisites.md)
2. [docs/01-reverse-proxy-setup.md](docs/01-reverse-proxy-setup.md)
3. [docs/02-roundrobin-and-weights.md](docs/02-roundrobin-and-weights.md)
4. [docs/03-least-conn.md](docs/03-least-conn.md)
5. [docs/04-iphash-and-hash.md](docs/04-iphash-and-hash.md)
6. [docs/05-failover-and-backup.md](docs/05-failover-and-backup.md)
7. [docs/06-split-and-l4.md](docs/06-split-and-l4.md)
8. [docs/07-custom-openresty.md](docs/07-custom-openresty.md)
9. [docs/08-client-apps.md](docs/08-client-apps.md)
10. [docs/developer-guide.md](docs/developer-guide.md)
11. [docs/internals-in-depth.md](docs/internals-in-depth.md)
12. [docs/infra-playbook.md](docs/infra-playbook.md)
13. [docs/09-lecture-runbook.md](docs/09-lecture-runbook.md)
14. [docs/architecture-cheat-sheet.md](docs/architecture-cheat-sheet.md)
15. [docs/command-index.md](docs/command-index.md)

## Teaching correction (say this out loud)

**A load balancer picks a peer for each request.** Nginx OSS methods are compiled C (`round_robin`, `least_conn`, `ip_hash`, `hash`, `random`). You can change the **key** (`hash $arg_user`). You cannot paste Python into `nginx.conf`. **Custom selection is Lua (OpenResty) or a C module.** Active health checks are Plus.

## Ports

| Port | What |
| --- | --- |
| 18080 | Nginx HTTP (the balancer) |
| 18081–18083 | Direct app-1..3 (bypass LB) |
| 18090 | TCP `stream` lab only |

## Repo map

```
docker-compose.yml              nginx:alpine + 3 apps
docker-compose.openresty.yml    OpenResty Lua balancer (exclusive)
config/algos/                   complete nginx.conf per algorithm
config/nginx.conf               active OSS file (copied from algos/)
config/openresty.conf           Lua balancer
html/demo.html                  projector live UI
backends/app/                   JSON identity server
scripts/                        up, switch-algo, hit, clients
client/                         Python + Java
docs/                           labs
```
