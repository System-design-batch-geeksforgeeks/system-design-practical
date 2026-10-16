# Architecture cheat sheet (project this)

Single-machine Docker cluster, **real** Cassandra protocols.

## Cluster on one Windows PC

```mermaid
flowchart TB
  subgraph host [Windows host + Docker Desktop]
    subgraph net [Docker network lecture-cassandra]
      n1[cassandra-1 seed dc1]
      n2[cassandra-2 dc1]
      n3[cassandra-3 dc1]
      n1 -- gossip 7000 --- n2
      n2 -- gossip 7000 --- n3
      n3 -- gossip 7000 --- n1
    end
    app[cqlsh or Python driver]
    app -->|CQL 9042| n1
    app -->|CQL 9043| n2
    app -->|CQL 9044| n3
  end
```

Optional `cassandra-4/5` live in **dc2** (same laptop, different snitch labels).

## Write path (normal mutation)

```mermaid
sequenceDiagram
  participant C as Client
  participant Q as Coordinator
  participant R1 as Replica A
  participant R2 as Replica B
  participant R3 as Replica C
  C->>Q: INSERT (partition key)
  Q->>Q: Murmur3 token + replica map
  Q->>R1: mutation
  Q->>R2: mutation
  Q->>R3: mutation
  Note over R1,R3: commitlog + memtable
  R1-->>Q: ack
  R2-->>Q: ack
  Q-->>C: success at QUORUM
```

## Read path (QUORUM)

```mermaid
sequenceDiagram
  participant C as Client
  participant Q as Coordinator
  participant R1 as Replica full read
  participant R2 as Replica digest
  C->>Q: SELECT WHERE pk = ?
  Q->>R1: data request
  Q->>R2: digest request
  R1-->>Q: row + timestamp
  R2-->>Q: digest
  alt mismatch
    Q->>R2: full read + repair write
  end
  Q-->>C: merged row
```

## Consistent hashing (sharding)

```text
Murmur3(partition key) -> token T in [-2^63, 2^63)

Ring (12 vnodes in this kit: 3 nodes × 4 tokens):
  ... n2 | n1 | n3 | n2 | n1 | n3 ...

Replicas = first RF distinct physical nodes walking clockwise from T
SimpleStrategy: ignore DC
NetworkTopologyStrategy: RF copies in each listed DC
```

## LSM on one replica

```mermaid
flowchart LR
  W[Write] --> CL[Commitlog]
  W --> MT[Memtable]
  MT -->|flush| SST1[SSTable gen 1]
  MT2[Later writes] -->|flush| SST2[SSTable gen 2]
  SST1 --> COMP[Compaction]
  SST2 --> COMP
  COMP --> SST3[SSTable gen 3]
```

Read = merge memtable ⊕ SSTables, last timestamp wins. Delete = tombstone write.

## Gossip and faults

```text
Every ~1s: pick peers, exchange digest, pull newer state
Phi accrual: "heartbeat stopped" => DN (still owns tokens)
Seed: first contact only, not a master
Hints: coordinator remembers a missed replica write for a while
Repair: operator anti-entropy for long outages
```

## LWT / Paxos (not cluster leader election)

```mermaid
sequenceDiagram
  participant C as Client
  participant P as Coordinator proposer
  participant R as Replica majority
  C->>P: INSERT ... IF NOT EXISTS
  P->>R: Prepare ballot
  R-->>P: promises + latest CAS data
  P->>P: evaluate IF
  P->>R: Propose value
  R-->>P: accepted
  P->>R: Commit
  Note over R: then normal LSM write
  P-->>C: applied true or false
```

Electorate = replicas of **that partition**. Another coordinator can start a **newer ballot**. No Raft primary.

## Consistency cheat

```text
QUORUM = floor(RF/2)+1     RF=3 => 2
Write QUORUM + Read QUORUM => overlapping replica
LOCAL_QUORUM / LOCAL_SERIAL => this DC only (needs NTS)
LWT uses SERIAL/LOCAL_SERIAL for the consensus read
```

## Commands worth memorizing

```text
nodetool status | ring | gossipinfo | getendpoints <ks> <table> <key>
nodetool flush | compact | tablestats
cqlsh: TRACING ON;  SELECT token(pk) ...
sstabledump  /opt/cassandra/tools/bin/sstabledump
```
