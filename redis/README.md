# Redis lecture kit (single Windows machine)

Parent index: [../README.md](../README.md). Run commands from **this `redis/` directory**.

Three Docker containers on one laptop are a **real Redis primary + replicas**. Sentinel failover and Redis Cluster hash slots are optional second topologies. What is *simulated* is geography and disk isolation — every process shares one kernel.

## Three perspectives

1. **Internals** — SDS/dict/listpack/skiplist, PSYNC, Sentinel vs slots: [docs/internals-in-depth.md](docs/internals-in-depth.md)
2. **Infra** — replica/Sentinel/Cluster compose: labs 01–04 and [docs/infra-playbook.md](docs/infra-playbook.md)
3. **Developer** — commands, cache-aside, Streams, Jedis: [docs/developer-guide.md](docs/developer-guide.md)

## What you can prove live vs what you only explain

| Topic | Live evidence on this laptop | Honest limit |
| --- | --- | --- |
| Primary / replica | `INFO replication`, write on redis-1, `GET` on redis-2 | Replica lag is local, not WAN |
| Persistence (AOF/RDB) | `.\data\redis-1\appendonlydir` and `dump.rdb` after `BGSAVE` | One host disk |
| TTL / eviction | `SET … EX`, `TTL`, `INFO memory` | We do not fill RAM to trigger eviction by default |
| Sentinel failover | Stop redis-1, `SENTINEL get-master-addr-by-name` | Failure is `docker stop`, not a NIC fault |
| Redis Cluster slots | `CLUSTER NODES`, `CLUSTER KEYSLOT`, Python slot printout | 6 tiny nodes, no reshard under load |
| Cache-aside / pub/sub / streams | Python clients | Pub/sub is not durable |

## Hardware

| Resource | Minimum | Comfortable |
| --- | --- | --- |
| RAM | 8 GB (Docker 2 GB) | 16 GB (Docker 4 GB) |
| Disk | 2 GB free | SSD |
| Software | Docker Desktop WSL2 | PowerShell 5.1+ |

Replica stack is light (~200 MB). Cluster (6 nodes) is still small. Do not run this beside Cassandra.

## Quick start (Windows PowerShell)

```powershell
cd redis
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\cluster-up.ps1
.\scripts\load-data.ps1
.\scripts\cluster-status.ps1
.\scripts\redis-cli.ps1
```

Git Bash / WSL / macOS / Linux:

```bash
chmod +x scripts/*.sh
./scripts/cluster-up.sh
./scripts/load-data.sh
```

Sentinel overlay: `.\scripts\cluster-up-sentinel.ps1`  
Redis Cluster (downs the replica stack): `.\scripts\cluster-up-cluster.ps1`

Stop (keep data): `.\scripts\cluster-down.ps1`  
Wipe: `.\scripts\reset-cluster.ps1`

## Lecture path (do these in order)

1. [docs/00-windows-prerequisites.md](docs/00-windows-prerequisites.md)
2. [docs/01-primary-replica-setup.md](docs/01-primary-replica-setup.md)
3. [docs/02-replication-and-persistence.md](docs/02-replication-and-persistence.md)
4. [docs/03-sentinel-failover.md](docs/03-sentinel-failover.md)
5. [docs/04-cluster-hash-slots.md](docs/04-cluster-hash-slots.md)
6. [docs/05-client-cache-pubsub-streams.md](docs/05-client-cache-pubsub-streams.md)
7. [docs/developer-guide.md](docs/developer-guide.md)
8. [docs/internals-in-depth.md](docs/internals-in-depth.md)
9. [docs/infra-playbook.md](docs/infra-playbook.md)
10. [docs/06-lecture-runbook.md](docs/06-lecture-runbook.md)
11. [docs/architecture-cheat-sheet.md](docs/architecture-cheat-sheet.md)
12. [docs/command-index.md](docs/command-index.md)

## Cluster layout

```
Windows host
  └─ Docker network lecture-redis
       ├─ redis-1  primary     host 6379
       ├─ redis-2  replica     host 6380
       └─ redis-3  replica     host 6381
       ├─ sentinel-1..3        host 26379–26381  (optional overlay)
```

Cluster-mode (separate compose): `redis-c1`…`redis-c6` on `lecture-redis-cluster`, host 7001–7006.

## Teaching correction (say this out loud)

**Sentinel is high availability for one primary.** After failover you still have one writable primary and a single keyspace. **Redis Cluster is sharding** (16384 hash slots). They solve different problems. Pub/sub is not a queue; **Streams** are the log.

## Ports used on the Windows host

| Port | Service |
| --- | --- |
| 6379 | Primary |
| 6380 / 6381 | Replicas |
| 26379–26381 | Sentinels |
| 7001–7006 | Cluster nodes (cluster compose only) |
| 17001–17006 | Cluster bus |

## Repo map

```
docker-compose.yml              primary + 2 replicas
docker-compose.sentinel.yml     overlay: 3 Sentinels
docker-compose.cluster.yml      6-node Cluster (exclusive)
seed/                           redis-cli bulk load
scripts/                        PowerShell + bash
client/                         cache-aside, pub/sub, streams, slots, commands
client/java/                    Jedis CommandsWalkthrough + CacheWalkthrough
docs/                           labs
data/                           AOF/RDB (gitignored)
```
