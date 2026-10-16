# Internals in depth — Redis

Not “Redis is a cache.” This is the in-memory data structures and the two *different* distributed modes.

## 1. Values are typed encodings, not JSON blobs

- **SDS** (simple dynamic string): len + alloc + buf. `GET`/`SET` of strings.
- **dict:** hash table (incremental rehash between two tables). Used for the keyspace and HASH.
- **listpack / ziplist (legacy):** compact sequential encoding for small LIST/HASH/ZSET.
- **quicklist:** list of listpacks (LIST).
- **skiplist + dict:** ZSET (O(log n) by score, O(1) by member).
- **intset / listpack:** small SET.
- **Rax:** radix tree (streams IDs, some cluster structures).
- **Stream:** listpack entries + radix tree of IDs; consumer groups store PEL (pending entries) like an unacked set.

`OBJECT ENCODING key` shows which encoding is live. Small hashes are not hashtables yet.

## 2. Single-threaded command execution (plus I/O threads)

The **execution** of commands on a key is serialized on the main thread (Redis 6+ can offload network reads). There is no row lock. Pipelines and Lua (`EVAL`) are atomic because they run to completion on that thread. This is why Redis is fast and why a slow `KEYS *` is a production incident.

## 3. Persistence: two logs

- **RDB:** fork + CoW dump (`BGSAVE`). Point-in-time snapshot. `dump.rdb`.
- **AOF:** append commands (`appendfsync always|everysec|no`). Redis 7 multi-part AOF in `appendonlydir/`. Rewrite (`BGREWRITEAOF`) compact.

Loss window = fsync policy + replica lag. This kit uses AOF everysec + light RDB.

## 4. Replication (PSYNC)

Replica sends `PSYNC replicationid offset`. Primary keeps a **replication backlog** (circular buffer). If the replica’s offset is still in the backlog: **partial resync**. Else: full RDB transfer. Async by default (`WAIT` is the sync primitive). Replica is **read-only** unless you enable replica writes (we do not).

## 5. Sentinel ≠ Cluster

**Sentinel:** gossip among sentinels + Raft-like majority to elect a new **primary for one keyspace**. Quorum, `down-after-milliseconds`, `parallel-syncs`. After failover you still have **one writable primary**. Clients should ask Sentinel for the current primary (`SENTINEL get-master-addr-by-name`), not hardcode `redis-1`.

**Cluster:** 16384 **hash slots**. `CRC16(key) mod 16384` (hash tags `{user}` take the substring). Gossip (`cluster bus` port +10000). `MOVED` / `ASK` redirects. Failover is **per slot range** (replica of that primary). This is sharding. `CLUSTER NODES` / `CLUSTER SLOTS`.

Sentinel failover (the actual votes):

1. `SDOWN` — this sentinel thinks the primary is down (`down-after-milliseconds`).
2. `ODOWN` — quorum of sentinels agree.
3. Sentinels run a **leader election among themselves** (Raft-like epoch + votes).
4. The winning sentinel picks a replica (priority, offset, runid) and `SLAVEOF NO ONE`.
5. Remaining replicas are re-pointed. Clients that still talk to the old IP write-fail until they refresh via Sentinel.

Cluster failover is **not** Sentinel: the replica of that hash-slot primary wins via cluster bus votes (`cluster-node-timeout`).

## 6. Pub/sub vs Streams

Pub/sub: fire-and-forget, no backlog. Streams: `XADD` appends IDs (`ms-seq`), `XREADGROUP` + `XACK` is competing consumers with a PEL. Not Kafka partitions; one stream key is one primary.
