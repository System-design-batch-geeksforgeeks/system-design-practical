# system-design-practical

Local system-design lecture kits.

Hands-on kits for teaching **real distributed systems on one machine**. Cassandra is the original kit; Redis, Kafka, Flink, Dgraph, Jenkins, Kubernetes, ClickHouse, PostgreSQL, and Nginx follow the same shape (Compose or kind, paired PowerShell/bash scripts, numbered labs, client demos). Cassandra’s *labs* are not copied onto the other products — each kit teaches that technology’s own internals and APIs.

**Run one kit at a time.** These stacks share a laptop, not a data center. Starting two JVM-heavy kits together will OOM Docker Desktop.

## Kits

| Kit | What you prove live | Docker RAM (comfortable) | Entry |
| --- | --- | --- | --- |
| [cassandra/](cassandra/) | Gossip, token ring, RF, coordinator, LSM, LWT | 6–8 GB | `cd cassandra` → `.\scripts\cluster-up.ps1` |
| [redis/](redis/) | Replication, Sentinel vs Cluster, RDB/AOF, cache/pubsub/streams clients | ~1–2 GB | `cd redis` → `.\scripts\cluster-up.ps1` |
| [kafka/](kafka/) | Partitions/ISR/consumer groups, **ZooKeeper mode and KRaft mode** (not both at once) | 4–6 GB | `cd kafka` → `.\scripts\cluster-up-kraft.ps1` or `cluster-up-zookeeper.ps1` |
| [flink/](flink/) | JobManager vs TaskManagers, checkpoints, watermarks, job submit | 3–4 GB | `cd flink` → `.\scripts\cluster-up.ps1` |
| [dgraph/](dgraph/) | Zero vs Alpha, tablets, DQL/GraphQL traversal | ~2 GB | `cd dgraph` → `.\scripts\cluster-up.ps1` |
| [jenkins/](jenkins/) | Controller vs agent, Jenkinsfile as source of truth, JCasC | ~2 GB | `cd jenkins` → `.\scripts\cluster-up.ps1` |
| [kubernetes/](kubernetes/) | kind cluster, scheduler, self-heal, rolling update, Service identity | 4–6 GB | `cd kubernetes` → `.\scripts\cluster-up.ps1` |
| [clickhouse/](clickhouse/) | MergeTree parts, ReplicatedMergeTree, Keeper, Distributed shards, OLAP SQL/Python/Java | 4–6 GB | `cd clickhouse` → `.\scripts\cluster-up.ps1` |
| [postgres/](postgres/) | WAL/MVCC, streaming replicas, **Citus** shards vs reference tables, SQL/Java | 3–4 GB | `cd postgres` → `.\scripts\cluster-up.ps1` or `cluster-up-citus.ps1` |
| [nginx/](nginx/) | Reverse proxy, WRR/least_conn/hash, failover, L4 stream, OpenResty custom Lua | ~1 GB | `cd nginx` → `.\scripts\cluster-up.ps1` or `cluster-up-openresty.ps1` |

Each kit is a **lecture folder**, not slides-only theory: every concept has a command, a file, or a log line.

## Three perspectives (every kit)

Every kit teaches the **same product** from three angles. Do not mix them into one vague “overview.”

| # | Perspective | What it answers | Where |
| --- | --- | --- | --- |
| 1 | **Internals** | Data structures, replication/sync, leader election, LSM/logs/memtables, distributed protocols — not slogans | `docs/internals-in-depth.md` |
| 2 | **Infra** | Compose/kind bring-up, fail a process, inspect disk/UI, recover | numbered labs + `docs/infra-playbook.md` |
| 3 | **Developer** | What the app API gives you: create/publish/query, return types, Python **and** Java walkthroughs | `docs/developer-guide.md` + `client/` + `client/java/` |

Example — Kafka: (1) partition log, `.index`, ISR/HW, KRaft Raft vs ZK `/controller`, group protocol; (2) `cluster-up-kraft` / `cluster-up-zookeeper`, stop a broker, dump segments; (3) `AdminClient.createTopics`, `Producer.send` → `RecordMetadata`, `Consumer.poll` → `ConsumerRecord` (`run-client -Demo admin|producer|consumer -Lang java`).

```powershell
cd kafka
.\scripts\cluster-up-kraft.ps1
.\scripts\load-topics.ps1
.\scripts\run-client.ps1 -Demo admin
.\scripts\run-client.ps1 -Demo producer -Lang java
.\scripts\run-client.ps1 -Demo consumer
```

## Hardware (shared lecture laptop)

| Resource | Minimum | Comfortable |
| --- | --- | --- |
| RAM | 16 GB (Docker 6 GB) | 32 GB (Docker 8 GB) |
| Disk | 15 GB free | SSD |
| CPU | 4 cores | 8 cores |
| Software | Docker Desktop with **WSL2** | PowerShell 5.1+ |

Kubernetes also needs **kind** and **kubectl** (see [kubernetes/docs/00-windows-prerequisites.md](kubernetes/docs/00-windows-prerequisites.md)).

## Quick start

```powershell
cd <this-repo>\cassandra          # or redis, kafka, flink, dgraph, jenkins, kubernetes, clickhouse, postgres, nginx
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\cluster-up.ps1          # kafka: cluster-up-kraft.ps1 or cluster-up-zookeeper.ps1; postgres Citus: cluster-up-citus.ps1; nginx custom: cluster-up-openresty.ps1
```

Git Bash / WSL / macOS / Linux:

```bash
cd cassandra                      # or redis, kafka, ...
chmod +x scripts/*.sh
./scripts/cluster-up.sh
```

Stop with that kit’s `cluster-down` script. Wipe with `reset-cluster`.

## Host port registry

Do not run two kits that need the same mental bandwidth; ports are unique so a leftover container is obvious.

| Port | Kit | What |
| --- | --- | --- |
| 9042–9046 | Cassandra | CQL |
| 6379 / 6380 / 6381 | Redis | Primary + replicas |
| 26379–26381 | Redis | Sentinels (overlay) |
| 7001–7006 | Redis | Cluster-mode nodes (separate compose) |
| 17001–17006 | Redis | Cluster bus |
| 19092 / 19093 / 19094 | Kafka | Brokers (KRaft **or** ZooKeeper mode) |
| 2181 / 2182 / 2183 | Kafka | ZooKeeper clients (ZK mode only) |
| 8090 | Kafka | Optional UI |
| 8081 | Flink | JobManager UI |
| 5080 | Dgraph | Zero |
| 8080 / 8083 | Dgraph | Alpha HTTP |
| 9080 / 9081 | Dgraph | Alpha gRPC |
| 8000 | Dgraph | Ratel UI |
| 8082 | Jenkins | Web UI |
| 50000 | Jenkins | Inbound agent port (unused by default) |
| 30080 | Kubernetes | kind NodePort → demo Service |
| 8123 / 8124 | ClickHouse | HTTP SQL → ch-01 / ch-02 |
| 8125 / 8126 | ClickHouse | HTTP → shard 2 (optional) |
| 9100–9103 | ClickHouse | Native protocol |
| 9181–9183 | ClickHouse | Keeper |
| 15432 / 15433 / 15434 | PostgreSQL | Primary+replicas **or** Citus coordinator+workers |
| 18080 | Nginx | HTTP load balancer |
| 18081–18083 | Nginx | Direct backends (bypass LB) |
| 18090 | Nginx | TCP `stream` lab |

Kafka KRaft controller listeners stay on the Docker network (not published). Never start ZooKeeper-mode and KRaft-mode Kafka together — they share 19092–19094. Never start Postgres streaming-replica compose and Citus compose together — they share 15432–15434. Never start Nginx OSS and OpenResty compose together — they share 18080–18083.

## Teaching contract

- **Three perspectives, always:** internals (data structures + distributed protocols) ≠ infra (compose/kind + failure drills) ≠ developer (Python/Java APIs and return types). Each kit has `docs/internals-in-depth.md`, `docs/infra-playbook.md`, and `docs/developer-guide.md`.
- **Live evidence** over slides. If you cannot show a command, say so in the kit’s honest-limits table.
- **Client labs are product-specific.** Redis cache-aside is not Cassandra token-aware routing. Kafka producers do not change between ZK and KRaft; the metadata quorum does. ClickHouse clients send SQL/HTTP blocks, not token-aware partition keys. Postgres streaming replicas are not Citus shards; Citus is not Patroni; CockroachDB is not PostgreSQL. Nginx OSS algorithms are compiled C; custom peer pick is OpenResty Lua, not a Python plugin.
- Geography, multi-AZ, and production TLS are **explained**, not simulated as WAN.

## Repo map

```
README.md           this index
cassandra/          original 3-node lecture cluster
redis/              primary/replica, Sentinel, Cluster
kafka/              ZooKeeper mode + KRaft mode
flink/              JobManager + 2 TaskManagers
dgraph/             Zero + 2 Alphas + Ratel
jenkins/            LTS + configuration as code
kubernetes/         kind (1 control-plane + 2 workers)
clickhouse/         1 shard x 2 replicas + Keeper (optional 2x2)
postgres/           primary + 2 standbys, exclusive Citus coordinator + 2 workers
nginx/              reverse proxy + 3 apps, exclusive OpenResty custom balancer
```
