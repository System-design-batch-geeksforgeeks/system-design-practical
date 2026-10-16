# Kafka lecture kit — ZooKeeper mode and KRaft mode

Parent index: [../README.md](../README.md). Run commands from **this `kafka/` directory**.

Two **mutually exclusive** stacks share broker host ports 19092–19094. Never start both. Producer and consumer **clients are identical** against either bootstrap; only the metadata quorum changes.

## Three perspectives

1. **Internals** — log segments, indexes, ISR/HW, controller vs partition leader, KRaft vs ZK metadata, group protocol: [docs/internals-in-depth.md](docs/internals-in-depth.md)
2. **Infra** — compose, fail brokers, inspect disks/ZK/quorum: labs 01–05 and [docs/infra-playbook.md](docs/infra-playbook.md)
3. **Developer** — Admin/Producer/Consumer in **Python and Java**, what `RecordMetadata` returns: [docs/developer-guide.md](docs/developer-guide.md)

## What you can prove live vs what you only explain

| Topic | Live evidence | Honest limit |
| --- | --- | --- |
| KRaft metadata quorum | `kafka-metadata-quorum.sh describe`, no ZK containers | One laptop, tiny metadata log |
| ZooKeeper metadata | `zookeeper-shell ls /brokers/ids`, `get /controller` | ZK ensemble on one kernel |
| Why KRaft exists | Stop all ZK nodes → brokers cannot serve metadata | Not a real ZK outage across racks |
| Partitions / RF / ISR | `kafka-topics --describe`, stop a broker, ISR shrinks | No disk failure |
| Consumer groups | Two Python workers split partitions | Threads, not two laptops |
| acks=1 vs all | Producer metadata + optional broker kill | Rarely hits min.insync in 30s |
| Offset commit | Manual commit then “crash” → redelivery | `__consumer_offsets` is small |

## Hardware

| Resource | Minimum | Comfortable |
| --- | --- | --- |
| RAM | 16 GB (Docker 4 GB) | 32 GB (Docker 6 GB) |
| Disk | 5 GB free | SSD |

KRaft is slightly lighter than ZK+brokers. Do not run Cassandra at the same time.

## Quick start — KRaft (default modern path)

```powershell
cd kafka
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\cluster-up-kraft.ps1
.\scripts\load-topics.ps1
.\scripts\cluster-status.ps1
```

## Quick start — ZooKeeper (classic control plane)

```powershell
.\scripts\reset-cluster.ps1
.\scripts\cluster-up-zookeeper.ps1
.\scripts\load-topics.ps1
```

Optional UI: `.\scripts\ui-up.ps1` → http://localhost:8090

Git Bash / macOS / Linux: `chmod +x scripts/*.sh` then the matching `.sh` scripts.

## Lecture path

1. [docs/00-windows-prerequisites.md](docs/00-windows-prerequisites.md)
2. [docs/01-kraft-setup.md](docs/01-kraft-setup.md)
3. [docs/02-zookeeper-setup.md](docs/02-zookeeper-setup.md)
4. [docs/03-zk-vs-kraft.md](docs/03-zk-vs-kraft.md)
5. [docs/04-partitions-isr.md](docs/04-partitions-isr.md)
6. [docs/05-consumer-groups.md](docs/05-consumer-groups.md)
7. [docs/06-client-producer-consumer.md](docs/06-client-producer-consumer.md)
8. [docs/developer-guide.md](docs/developer-guide.md) — Admin/Producer/Consumer walkthroughs (Python + Java)
9. [docs/internals-in-depth.md](docs/internals-in-depth.md) — log, ISR, controller, groups
10. [docs/infra-playbook.md](docs/infra-playbook.md) — operator poke sheet
11. [docs/07-lecture-runbook.md](docs/07-lecture-runbook.md)
12. [docs/architecture-cheat-sheet.md](docs/architecture-cheat-sheet.md)
13. [docs/command-index.md](docs/command-index.md)

## Layout

```
KRaft
  kafka-1, kafka-2, kafka-3   process.roles=broker,controller
  host 19092 / 19093 / 19094    controller on :9093 inside Docker only

ZooKeeper mode
  zookeeper-1..3   host 2181–2183
  kafka-1..3       same host broker ports
```

## Teaching correction (say this out loud)

**The producer/consumer API does not change between ZooKeeper and KRaft.** Clients bootstrap brokers. Partitions, not topics, are the unit of parallelism. ZooKeeper is not “Kafka’s database of messages”; it (used to) store **membership and controller** metadata. KRaft stores that in the Kafka metadata log (`__cluster_metadata`).

## Ports

| Port | What |
| --- | --- |
| 19092–19094 | Brokers (either mode) |
| 2181–2183 | ZooKeeper clients (ZK mode only) |
| 8090 | Optional Kafka UI |

## Repo map

```
docker-compose.kraft.yml
docker-compose.zookeeper.yml
scripts/          cluster-up-kraft, cluster-up-zookeeper, shared clients
client/           Python: keyed, group, acks, commit, admin/producer/consumer walkthroughs
client/java/      Java kafka-clients walkthroughs (Admin, Producer, Consumer)
docs/             labs + internals + infra playbook + developer guide
data/             kraft/ or zk/ logs (gitignored)
```
