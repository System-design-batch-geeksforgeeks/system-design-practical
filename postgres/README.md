# PostgreSQL lecture kit (streaming replicas + Citus)

Parent index: [../README.md](../README.md). Run commands from **this `postgres/` directory**.

Vanilla Postgres on one laptop is a **real primary + hot standbys** (WAL streaming). **Citus** is a **real Postgres extension** that shards tables across worker instances. The two stacks share host ports 15432–15434 — never start both. What is *simulated* is geography. **Patroni** (etcd leader election) is explained, not run.

## Three perspectives

1. **Internals** — heap/MVCC, WAL, vacuum, streaming, Citus `pg_dist_*`: [docs/internals-in-depth.md](docs/internals-in-depth.md)
2. **Infra** — compose, promote, Citus workers: labs 01–05 and [docs/infra-playbook.md](docs/infra-playbook.md)
3. **Developer** — SQL, `RETURNING`, psycopg + JDBC: [docs/developer-guide.md](docs/developer-guide.md)

## What you can prove live vs what you only explain

| Topic | Live evidence | Honest limit |
| --- | --- | --- |
| Primary / hot standby | `pg_stat_replication`, `pg_is_in_recovery()` | One kernel |
| WAL / LSN | `pg_wal/`, `pg_current_wal_lsn()` | Tiny segments |
| Promote | `pg_promote()` on replica-1 | replica-2 not auto-rewound |
| Citus shards | `pg_dist_shard`, `citus_get_active_worker_nodes()` | 2 workers |
| Reference vs distributed | `cities` vs `events` | Tiny data |
| Patroni / etcd HA | — | **Explain only** |
| Cockroach / Yugabyte | — | Not PostgreSQL |

## Hardware

| Resource | Minimum | Comfortable |
| --- | --- | --- |
| RAM | 16 GB (Docker 3 GB) | 32 GB (Docker 4 GB) |
| Disk | 3 GB free | SSD |
| Software | Docker Desktop WSL2 | PowerShell 5.1+ |

Do not run Cassandra or Kafka at the same time.

## Quick start — streaming replicas

```powershell
cd postgres
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
.\scripts\cluster-status.ps1
.\scripts\psql.ps1
```

```bash
chmod +x scripts/*.sh config/replica-entrypoint.sh
./scripts/cluster-up.sh
./scripts/load-schema.sh
```

## Quick start — Citus (exclusive)

```powershell
.\scripts\reset-cluster.ps1
.\scripts\cluster-up-citus.ps1
.\scripts\load-schema.ps1
.\scripts\run-client.ps1 -Demo citus
```

## Lecture path (do these in order)

1. [docs/00-windows-prerequisites.md](docs/00-windows-prerequisites.md)
2. [docs/01-primary-replica-setup.md](docs/01-primary-replica-setup.md)
3. [docs/02-wal-and-replication.md](docs/02-wal-and-replication.md)
4. [docs/03-promote-replica.md](docs/03-promote-replica.md)
5. [docs/04-citus-distributed.md](docs/04-citus-distributed.md)
6. [docs/05-distributed-vs-reference.md](docs/05-distributed-vs-reference.md)
7. [docs/06-client-sql.md](docs/06-client-sql.md)
8. [docs/developer-guide.md](docs/developer-guide.md)
9. [docs/internals-in-depth.md](docs/internals-in-depth.md)
10. [docs/infra-playbook.md](docs/infra-playbook.md)
11. [docs/07-lecture-runbook.md](docs/07-lecture-runbook.md)
12. [docs/architecture-cheat-sheet.md](docs/architecture-cheat-sheet.md)
13. [docs/command-index.md](docs/command-index.md)

## Teaching correction (say this out loud)

**Replication is not sharding.** A hot standby is a second copy of the same heap. **Citus shards** `events` by `user_id` across workers; the app still talks SQL to the coordinator. **Patroni** would elect a single primary; it is not Citus. **CockroachDB is not PostgreSQL.**

## Ports

| Port | Streaming stack | Citus stack |
| --- | --- | --- |
| 15432 | primary | coordinator |
| 15433 | replica-1 | worker-1 |
| 15434 | replica-2 | worker-2 |

## Repo map

```
docker-compose.yml              primary + 2 standbys
docker-compose.citus.yml        coordinator + 2 workers (exclusive)
config/                         pg_hba, replicator init, replica entrypoint
sql/                            schema, sample rows, Citus DDL
scripts/                        PowerShell + bash
client/                         sql, replica read, citus walkthrough
client/java/                    JDBC SqlWalkthrough
docs/                           labs
data/                           PGDATA (gitignored)
```
