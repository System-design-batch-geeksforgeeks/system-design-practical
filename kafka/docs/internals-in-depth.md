# Internals in depth — Kafka (not the slide version)

This is **perspective 1**: what the broker actually stores and how replicas agree. Pair with the infra labs (perspective 2) when you want to *see* a file or a ZK node. The developer guide (perspective 3) never needs these structures — that is the point of the client API.

## 1. The unit of storage is a partition log, not a topic

A topic is a name + config. Bytes live in **partitions**. Each partition is an **append-only log of records**, each record identified by a monotonically increasing **offset** (64-bit, per partition).

On disk (KRaft kit: `kafka/data/kraft/kafka-N`; ZK kit: `kafka/data/zk/kafka-N`) a partition directory looks like:

```text
lecture-events-0/
  00000000000000000000.log         # record batches (the actual bytes)
  00000000000000000000.index       # offset → file position (sparse, binary search)
  00000000000000000000.timeindex   # timestamp → offset
  leader-epoch-checkpoint          # leader epoch → start offset
  partition.metadata               # (KRaft / newer) topic id
```

When the active segment grows past `log.segment.bytes`, Kafka **rolls** a new base offset. Retention (`log.retention.hours` / bytes) deletes **whole segments** whose last offset is old enough. Compaction (`cleanup.policy=compact`) is a different pass: for each key, keep the latest value, tombstone (`null` value) deletes the key.

**Offset index:** not one entry per record. It is sparse (every ~4 KB of log by default). Lookup = binary search the index, then scan the log. That is why `fetch` by offset is O(log segments + scan), not a hash table of every offset.

**Record batch (v2 format):** magic byte, CRC, attributes (compression codec), last offset delta, base timestamp, producer id / epoch / sequence (for idempotence), then records. Compression is **per batch**, not per message. The producer builds batches; the broker stores them mostly as-is.

## 2. Produce path (leader)

1. Client `MetadataRequest` → which broker is **leader** for each partition (cached, refreshed on `NOT_LEADER_OR_FOLLOWER`).
2. `RecordAccumulator` on the client groups by (topic, partition). `linger.ms` + `batch.size` decide when a batch is ready. A background **Sender** thread writes `ProduceRequest`s.
3. Only the **partition leader** accepts produces. Followers never take client writes.
4. Leader appends to its **local log** (page cache + later `fdatasync` depending on `flush` settings — default is OS page cache, durability is “replicated,” not “fsynced on every produce”).
5. Leader’s **Log End Offset (LEO)** advances immediately. The **High Watermark (HW)** does **not** until replicas have the record.
6. `acks=0`: client does not wait. `acks=1`: leader ack after local append. `acks=all` (`-1`): wait until **all in-sync replicas** have the record (actually: until HW can advance given `min.insync.replicas`).
7. Response `RecordMetadata`: topic, partition, offset, timestamp, serialized key/value sizes. That offset is the **log offset**, not a UUID.

If `acks=all` and `min.insync.replicas=2` and ISR has only the leader, the produce **fails** (`NOT_ENOUGH_REPLICAS`). That is the durability/availability tradeoff.

## 3. Replica fetch, ISR, HW

Followers run **replica fetcher threads** against the leader (`FetchRequest` from their LEO). This is the same fetch machinery as consumers, with `replica_id` set.

- **LEO:** last offset on **this** broker’s log (next offset to write).
- **HW:** max offset **all ISR members** have, as known to the leader. Consumers with `read_committed` / default isolation still only read up to HW (`read_uncommitted` also does not go past HW for ordinary topics). You cannot read a produce that has not replicated to the ISR.

A replica stays in ISR if it is alive and not lagging past `replica.lag.time.max.ms` (caught up within that time). ISR is a **set of brokers for that partition**, stored in metadata (ZK `/brokers/topics/...` historically; KRaft metadata records now).

**Leader election (partition, not cluster):** the controller picks a new leader from ISR (preferred replica is `preferred.leader`, unclean election is off by default — `unclean.leader.election.enable=false` means **never** elect an out-of-ISR replica, so you may have no leader rather than lost tail records).

**Leader epoch:** incremented each time a new leader is elected. Epoch checkpoints stop the old “offset-only” truncation bugs (a follower that had uncommitted tail from an old leader truncates to the epoch start).

## 4. Cluster controller vs partition leader

Two different elections. Do not conflate them.

| | Partition leader | Cluster controller |
| --- | --- | --- |
| Scope | One partition’s log | Cluster metadata (topics, ISR, assignments) |
| Who | One broker in that partition’s ISR | One broker (or KRaft voter) |
| Failover | Controller assigns new leader | Remaining controllers/voters elect |

**ZooKeeper mode:** controller is the broker that wins an **ephemeral znode** `/controller`. Brokers register under `/brokers/ids/{id}` (ephemeral). Session timeout → znode gone → controller reassignment. Metadata (topic configs, replica assignments) lived in ZK; brokers cached it and watched.

**KRaft mode:** metadata is itself a Kafka log (`__cluster_metadata` internally). Voters run Raft. `kafka-metadata-quorum.sh describe --status` shows Leader and voters. No ZK. The **active controller** is the Raft leader. Metadata records (TopicRecord, PartitionChangeRecord, …) are appended to that log; brokers replay it.

Clients **do not** talk to ZK or to the KRaft quorum. They bootstrap **any broker** (`bootstrap.servers`) and get metadata from the cluster.

## 5. Consumer groups and the group coordinator

`group.id` is not “a thread name.” It is a **group** whose membership is stored by a **group coordinator** (a broker, assigned by hash of group id onto `__consumer_offsets` partitions).

Protocol (classic):

1. `FindCoordinator` → which broker owns this group.
2. `JoinGroup` — members send (optional) subscription + user data. Coordinator picks a **leader** (group leader, not partition leader) who runs the **assignor** (`range`, `roundrobin`, `sticky`, `cooperative-sticky`).
3. `SyncGroup` — assignment sent to all members: `topic-partition → member`.
4. `Heartbeat` — if missed past `session.timeout.ms`, member is removed → **rebalance** (stop-the-world with eager protocol; incremental with cooperative).
5. `OffsetCommit` / `OffsetFetch` — committed offsets live in `__consumer_offsets` as a compacted topic: key `(group, topic, partition)` → offset + metadata.

**At-least-once:** commit **after** processing. Crash before commit → redelivery.  
**At-most-once:** commit **before** processing. Crash → lost records.  
**Exactly-once (EOS):** idempotent producer + transactions (`enable.idempotence`, `transactional.id`); consumers `isolation.level=read_committed`. This kit’s Python demos do **not** enable EOS; say so.

Assignors: **one partition → at most one member of a given group**. A second group is an independent cursor on the same log (fan-out).

## 6. Idempotent producer (why sequence numbers exist)

Without idempotence, a producer retry after a timeout can duplicate a batch the leader already appended. With `enable.idempotence=true` the broker tracks `(producerId, epoch, sequence)` per partition and **drops duplicates**. `acks` is forced to `all`. kafka-python support is weaker than the Java client; the Java walkthrough can set `enable.idempotence=true`.

## 7. What a consumer record contains

`ConsumerRecord`: topic, partition, offset, timestamp (create vs log-append), timestamp type, key, value, headers, leader epoch. **There is no “ack the message” RPC** like a queue delete. You advance the committed offset. Other groups are unaffected. The log is still there until retention.

## 8. Fetch path, page cache, zero-copy

Consumers and followers both send `FetchRequest`: replica id (or `-1` for consumers), `fetch_offset`, `min_bytes` / `max_wait_ms` / `max_bytes`.

If the leader does not yet have `min_bytes` of data, the request sits in the **purgatory** until data arrives or `max_wait_ms` expires. That is how Kafka avoids busy-polling the disk.

The broker serves bytes from **OS page cache** when possible (`sendfile` / `transferTo` — “zero copy”: data is not copied into user-space Java heaps on the read path). The first consumer after a write often hits cache; a cold consumer scanning old segments hits disk. There is no separate “message store” process: the `.log` files **are** the store.

`log.flush.interval.messages` / `log.flush.interval.ms` control when Kafka calls `fdatasync`. Defaults are “rarely, trust replication.” Durability of `acks=all` is **ISR copies**, not a guaranteed fsync on the leader.

## 9. Controller failover in more detail

**ZK mode:** brokers compete with an ephemeral sequential znode under `/controller`. The smallest (or the holder of `/controller`) is the controller. The controller:

1. Watches `/brokers/ids` for membership.
2. On broker death, for each partition whose replica set included that broker: shrink ISR if needed, elect a new leader from remaining ISR, write new leader/ISR into ZK, send `LeaderAndIsr` and `UpdateMetadata` to brokers.

Controller **epochs** (ZK) / **metadata versions** (KRaft) fence stale controllers so a partitioned old controller cannot apply updates.

**KRaft:** voters append `RegisterBrokerRecord`, `PartitionChangeRecord`, etc. to `__cluster_metadata`. The Raft **leader** is the active controller. Brokers (even combined `broker,controller` processes in this kit) replay the metadata log. `kafka-metadata-quorum.sh describe --status` shows `LeaderId`, `LeaderEpoch`, `HighWatermark`, voter lag.

Partition leader election is **not** Raft. Raft is only for **cluster metadata**. Partition leadership is still “controller picks from ISR.”

## 10. Transactions (EOS) — structures, even if demos skip them

- **Transaction coordinator:** a broker, hashed by `transactional.id` onto `__transaction_state` partitions (compacted).
- Producer `initTransactions` → PID + epoch. `beginTransaction` → produce to user partitions with transactional records → `commitTransaction` writes a **transaction marker** (COMMIT/ABORT) to each involved partition.
- Consumers with `isolation.level=read_committed` do not return records past an **LSO (Last Stable Offset)** — they wait until markers arrive, and they skip aborted batches.
- This kit’s Python walkthroughs are **at-least-once**. Java can set `enable.idempotence=true` without full transactions.

## 11. `__consumer_offsets`

Internal compacted topic, typically 50 partitions. Group coordinator = leader of `hash(group.id) % num_partitions`. Offset commit is itself a Kafka produce. That is why “the consumer committed” is durable the same way user data is (acks/ISR of that internal topic).

## 12. Honest mapping to this laptop

You can `ls` segment files, `kafka-dump-log`, stop a broker and watch ISR shrink, watch `/controller` or KRaft quorum. You cannot see real fsync/disk failure, rack-aware replica placement, or a 100 TB compacted topic. Treat the structures as real; treat the scale as fake.
