# Internals in depth — Cassandra

Labs 02–07 *show* these mechanisms. This page names the **data structures and protocols** so “gossip” and “LSM” are not slogans.

## 1. There is no cluster leader for ordinary reads/writes

Every node is a peer. A **coordinator** is whoever the client contacted for *this* request. Seed nodes are **gossip entry points**, not masters. LWT uses **Paxos per partition**, not Raft for the cluster (lab 07).

## 2. Partitioning: Murmur3, tokens, vnodes

- Partition key → **Murmur3** 64-bit token (actually Cassandra uses a signed long; Python `murmur3` in the driver matches `token()` in CQL).
- The ring is the circle of tokens. This kit uses **4 vnodes/node** (`CASSANDRA_NUM_TOKENS=4`) so `nodetool ring` is readable. Production often uses 16.
- Each vnode is a token range. A partition lives on the node whose token is the first clockwise owner, then RF-1 further replicas (SimpleStrategy) or per-DC (NTS).
- `system.local` / `system.peers` store tokens; gossip disseminates them.

## 3. Gossip and failure detection (not heartbeats to a master)

- **Gossip protocol (Phi Accrual):** each node maintains an arrival-time window of gossip from each peer and computes a suspicion level **φ**. Above a threshold, the peer is marked dead (`DN`). This is *adaptive*, not a fixed timeout only.
- State: generation + version (heartbeats). `nodetool gossipinfo` dumps this.
- **Seeds** are first contacts; they are not unique sources of truth.
- Failure is **process death** in this kit, not packet loss. Hinted handoff stores missed writes in `hints/` on the coordinator until the replica is back.

## 4. Write path (ordinary)

1. Client native protocol (CQL) to coordinator `:9042`.
2. Coordinator hashes, picks replicas, sends mutations (internode 7000).
3. Each replica: append **commitlog** (sequential, fsync policy `commitlog_sync`) **and** put cells in the **memtable** (skip-list / Trie memtable depending on version).
4. Replica acks. Coordinator waits for **consistency level** (ONE / QUORUM / ALL / LOCAL_QUORUM).
5. When memtable hits threshold: **flush** → SSTable in `data/`. Commitlog segments covering those mutations can be recycled.

## 5. LSM: SSTable layout (lab 06 is the live version)

An SSTable is several files, not one:

- `*-Data.db` — blocks of partitions (cells, clustering)
- `*-Index.db` — partition key → position in Data
- `*-Summary.db` — sampled index (memory)
- `*-Filter.db` — **Bloom filter** (maybe-in-this-file)
- `*-CompressionInfo.db`, `*-TOC.txt`, `*-Statistics.db`

Reads: memtable + all relevant SSTables, merge by timestamp (LWW). Tombstones are cells with a deletion time; GC grace must pass before compaction drops them.

**Compaction (STCS in this kit):** similar-sized SSTables merge. UCS/LCS exist; we do not pretend this laptop shows leveled production behavior.

## 6. Read path and read repair

Coordinator may read from CL replicas and **digest** others. Mismatch → read repair (blocking or background). This is *not* anti-entropy repair (`nodetool repair`, Merkle trees over ranges). Merkle repair is explained, not run as a 3-hour job here.

## 7. LWT / Paxos (not Raft)

For `IF NOT EXISTS` / `IF col = x`:

- Prepare / Propose / Commit among **replicas of that partition**.
- Any coordinator can be the **proposer**.
- `system.paxos` stores promises. Serial consistency (`SERIAL` / `LOCAL_SERIAL`) is the Paxos quorum, separate from the subsequent write CL.

## 8. What the driver adds (application touching internals)

Token-aware load balancing: driver keeps the token map from `system.local/peers` and **prefers a replica as coordinator** so the extra hop dies. Round-robin coordinators still work; more intra-cluster traffic. That is why `token_aware_demo.py` prints coordinator host.
