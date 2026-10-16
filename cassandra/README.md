# Cassandra lecture cluster (single Windows machine)

Parent index: [../README.md](../README.md). Run all commands from **this directory**.

**Yes, this is possible.** You do not need three physical servers. Apache Cassandra is a peer-to-peer database: three Docker containers on one laptop form a real cluster. Gossip, consistent hashing, replication, coordinator routing, LSM files on disk, and lightweight transactions (Paxos) all run for real. What is *simulated* is geography — “dc2” is another container, not another city.

This folder is a **hands-on lecture kit**, not slides-only theory. Every concept has a command, a file to open, or a log line to read. Run commands from this `cassandra/` directory, not from the parent repo root.

## Three perspectives

1. **Internals** — Murmur3/vnodes, phi gossip, LSM files, Paxos per partition: [docs/internals-in-depth.md](docs/internals-in-depth.md)
2. **Infra** — compose, nodetool, kill nodes, SSTables: labs 01–07 and [docs/infra-playbook.md](docs/infra-playbook.md)
3. **Developer** — CQL + Python/Java drivers, CL, coordinators: [docs/developer-guide.md](docs/developer-guide.md)

## What you can prove live vs what you only explain

| Topic | Live evidence on this laptop | Honest limit |
| --- | --- | --- |
| Gossip membership / failure detection | `nodetool gossipinfo`, `nodetool status`, stop a container, `is now DOWN` in logs | Failure is a stopped process, not a real NIC/rack fault |
| Consistent hashing / vnodes / sharding | `nodetool ring`, `getendpoints`, Python token printout | 4 vnodes/node so the ring fits on a whiteboard |
| Replication (SimpleStrategy) | Same partition on 3 data directories after flush | All replicas share one disk/kernel |
| NetworkTopologyStrategy | Optional 5-node overlay (`dc1` + `dc2`) | DCs are labels + snitch, not WAN latency |
| Coordinator query routing | `TRACING ON`, driver coordinator host | Client is on the Docker network |
| LSM (memtable → commitlog → SSTable → compaction → tombstones) | Explorer/`data/node*`, `sstabledump`, `nodetool flush/compact` | Tiny data volumes |
| Fault tolerance (hints, CL=QUORUM) | Kill node 3, keep reading/writing | No real rack/power failure |
| LWT / Paxos | `TRACING ON`, `IF NOT EXISTS` race, `system.paxos` | **Not** Raft-style cluster leader election (see lab 07) |

## Hardware (Windows lecture machine)

| Resource | Minimum | Comfortable |
| --- | --- | --- |
| RAM | 16 GB (Docker 6 GB) | 32 GB (Docker 8 GB) |
| Disk | 10 GB free | SSD |
| CPU | 4 cores | 8 cores |
| Software | Docker Desktop with **WSL2** backend | PowerShell 5.1+ |

3 nodes × 512 MB heap ≈ 1.5 GB Java heap, plus JVM/OS overhead. Give Docker **at least 6 GB**. The optional 5-node multi-DC lab needs **~8 GB** for Docker.

## Quick start (Windows PowerShell)

```powershell
cd cassandra
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\cluster-up.ps1      # 3–6 minutes first time
.\scripts\load-schema.ps1
.\scripts\cluster-status.ps1
.\scripts\cqlsh.ps1           # interactive CQL
```

Git Bash / WSL / macOS / Linux:

```bash
cd cassandra
chmod +x scripts/*.sh
./scripts/cluster-up.sh
./scripts/load-schema.sh
```

Stop (keep data): `.\scripts\cluster-down.ps1`  
Wipe everything before the next lecture: `.\scripts\reset-cluster.ps1`

## Lecture path (do these in order)

1. [docs/00-windows-prerequisites.md](docs/00-windows-prerequisites.md) — Docker Desktop, memory, ports  
2. [docs/01-cluster-setup.md](docs/01-cluster-setup.md) — bring up 3 nodes, first `nodetool status`  
3. [docs/02-gossip-and-fault-tolerance.md](docs/02-gossip-and-fault-tolerance.md) — gossip, kill a node, hints  
4. [docs/03-consistent-hashing-partitioning.md](docs/03-consistent-hashing-partitioning.md) — token ring, sharding  
5. [docs/04-replication-strategies.md](docs/04-replication-strategies.md) — RF, Simple vs NetworkTopology  
6. [docs/05-query-routing-coordinator.md](docs/05-query-routing-coordinator.md) — coordinator, tracing, drivers  
7. [docs/06-lsm-tree-storage.md](docs/06-lsm-tree-storage.md) — commitlog, memtable, SSTables, compaction  
8. [docs/07-lightweight-transactions.md](docs/07-lightweight-transactions.md) — Paxos from traces and logs  
9. [docs/08-application-vs-infra.md](docs/08-application-vs-infra.md) — client path vs on-disk path  
10. [docs/developer-guide.md](docs/developer-guide.md) — CQL, Python + Java  
11. [docs/internals-in-depth.md](docs/internals-in-depth.md)  
12. [docs/infra-playbook.md](docs/infra-playbook.md)  
13. [docs/09-lecture-runbook.md](docs/09-lecture-runbook.md) — timed 90-minute and 3-hour scripts  
14. [docs/architecture-cheat-sheet.md](docs/architecture-cheat-sheet.md) — one-page diagrams for projection  
15. [docs/command-index.md](docs/command-index.md) — print this for the lectern  

## Cluster layout

```
Windows host (Docker Desktop / WSL2)
  └─ Docker network lecture-cassandra
       ├─ cassandra-1  dc1  seed     host port 9042
       ├─ cassandra-2  dc1           host port 9043
       ├─ cassandra-3  dc1           host port 9044
       ├─ cassandra-4  dc2  (optional overlay)
       └─ cassandra-5  dc2  (optional overlay)
```

- **4 tokens per node** (`CASSANDRA_NUM_TOKENS=4`) so `nodetool ring` is readable in class. Production often uses 16.  
- **GossipingPropertyFileSnitch** so DC/rack labels are real configuration, not decoration.  
- Data is bind-mounted to `.\data\node1`, `node2`, `node3` so you can open SSTables in File Explorer during the LSM lab.

## Teaching correction (say this out loud)

Cassandra is **leaderless** for ordinary reads and writes. Lightweight transactions use **Paxos among the replicas of one partition**. Any coordinator can be the Paxos *proposer* for that request. That is **not** electing a cluster leader like ZooKeeper, etcd, or Raft.

## Ports used on the Windows host

| Port | Service |
| --- | --- |
| 9042 | CQL native protocol → node 1 |
| 9043 | CQL → node 2 |
| 9044 | CQL → node 3 |
| 9045 / 9046 | CQL → dc2 nodes (optional) |

Internode gossip (7000) and JMX (7199) stay on the Docker network. You talk to the cluster with `docker exec`, not with those host ports.

## Repo map

```
docker-compose.yml              3-node cluster
docker-compose.multi-dc.yml     add dc2
cql/                            schema + sample rows
scripts/                        PowerShell + bash helpers
client/                         Python demos + crud walkthrough
client/java/                    DataStax Java driver walkthroughs
docs/                           labs you run in class
data/                           created at runtime (gitignored)
```
