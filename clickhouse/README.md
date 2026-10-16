# ClickHouse lecture kit (open-source OLAP)

Parent index: [../README.md](../README.md). Run commands from **this `clickhouse/` directory**.

Two ClickHouse replicas on one laptop are a **real ReplicatedMergeTree shard**, coordinated by **ClickHouse Keeper** (not Kafka’s ZooKeeper, not Cassandra gossip). What is *simulated* is geography — every process shares one kernel. A **Distributed** table is a query router, not a third copy of the data.

## Three perspectives

1. **Internals** — granules, parts, Keeper Raft, Distributed router: [docs/internals-in-depth.md](docs/internals-in-depth.md)
2. **Infra** — compose, replicas, optional 2×2: labs 01–05 and [docs/infra-playbook.md](docs/infra-playbook.md)
3. **Developer** — HTTP SQL, Python + JDBC: [docs/developer-guide.md](docs/developer-guide.md)

## What you can prove live vs what you only explain

| Topic | Live evidence | Honest limit |
| --- | --- | --- |
| Keeper quorum | 3 keeper containers, CH `system.zookeeper` | One laptop, not a ZK ensemble for Kafka |
| MergeTree parts | `system.parts`, files under `data/ch-01/...` | Tiny data |
| `ORDER BY` as index | `EXPLAIN indexes = 1`, `PREWHERE city = …` | Granularity 8192, not a B-tree |
| Replication | Insert on ch-01, `count()` on ch-02 | Async; `docker stop`, not a NIC fault |
| Distributed / shards | Optional 2×2 overlay, `shardNum()` | Same disk/kernel |
| Mutations | `ALTER DELETE`, `system.mutations` | Not OLTP row update |
| Python HTTP client | batch insert vs row loop, GROUP BY | Client is on the Docker network |

## Hardware

| Resource | Minimum | Comfortable |
| --- | --- | --- |
| RAM | 16 GB (Docker 4 GB) | 32 GB (Docker 6 GB) |
| Disk | 4 GB free | SSD |
| Software | Docker Desktop WSL2 | PowerShell 5.1+ |

Default stack: 3 Keeper + 2 ClickHouse ~3–4 GB Docker RAM. Sharded 2×2 needs ~5–6 GB. Do not run Cassandra or Kafka at the same time.

## Quick start (Windows PowerShell)

```powershell
cd clickhouse
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
.\scripts\cluster-status.ps1
.\scripts\clickhouse-client.ps1
```

Git Bash / WSL / macOS / Linux:

```bash
chmod +x scripts/*.sh
./scripts/cluster-up.sh
./scripts/load-schema.sh
```

Two-shard overlay (exclusive, same shard-1 ports): `.\scripts\cluster-up-sharded.ps1` then `load-schema` again.

Stop (keep data): `.\scripts\cluster-down.ps1`  
Wipe: `.\scripts\reset-cluster.ps1`

## Lecture path (do these in order)

1. [docs/00-windows-prerequisites.md](docs/00-windows-prerequisites.md)
2. [docs/01-cluster-setup.md](docs/01-cluster-setup.md)
3. [docs/02-mergetree-and-order-by.md](docs/02-mergetree-and-order-by.md)
4. [docs/03-replication-and-keeper.md](docs/03-replication-and-keeper.md)
5. [docs/04-distributed-and-sharding.md](docs/04-distributed-and-sharding.md)
6. [docs/05-mutations-not-oltp.md](docs/05-mutations-not-oltp.md)
7. [docs/06-client-sql-python.md](docs/06-client-sql-python.md)
8. [docs/developer-guide.md](docs/developer-guide.md)
9. [docs/internals-in-depth.md](docs/internals-in-depth.md)
10. [docs/infra-playbook.md](docs/infra-playbook.md)
11. [docs/07-lecture-runbook.md](docs/07-lecture-runbook.md)
12. [docs/architecture-cheat-sheet.md](docs/architecture-cheat-sheet.md)
13. [docs/command-index.md](docs/command-index.md)

## Cluster layout

```
Windows host
  └─ Docker network lecture-clickhouse
       ├─ keeper-1..3     host 9181–9183
       ├─ ch-01  shard 01 replica ch-01   HTTP 8123  native 9100
       ├─ ch-02  shard 01 replica ch-02   HTTP 8124  native 9101
       ├─ ch-03  shard 02 (optional)      HTTP 8125  native 9102
       └─ ch-04  shard 02 (optional)      HTTP 8126  native 9103
```

## Teaching correction (say this out loud)

ClickHouse is a **column store**. `ORDER BY` is how parts are laid out on disk (sparse primary index), not “sort the SELECT output.” A **Distributed** table routes queries; **ReplicatedMergeTree** stores rows. **Keeper coordinates replicas**; it does not hold the fact table. `ALTER DELETE` is a mutation, not an OLTP row delete.

## Ports used on the Windows host

| Port | Service |
| --- | --- |
| 8123 / 8124 | HTTP SQL → ch-01 / ch-02 |
| 8125 / 8126 | HTTP → shard 2 (sharded compose) |
| 9100–9103 | Native TCP (container 9000) |
| 9181–9183 | Keeper clients |

## Repo map

```
docker-compose.yml              1 shard x 2 replicas + 3 Keeper
docker-compose.sharded.yml      2 shards x 2 replicas (exclusive)
config/                         cluster XML, macros, Keeper, users
sql/                            schema, sample rows, shard query
scripts/                        PowerShell + bash
client/                         batch insert, aggregate, replica read, sql walkthrough
client/java/                    JDBC SqlWalkthrough
docs/                           labs
data/                           parts + keeper logs (gitignored)
```
