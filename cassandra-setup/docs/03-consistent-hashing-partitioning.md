# 03 — Consistent hashing, partitioning, and sharding

**Goal:** Show that a partition key is hashed onto a token ring, that each node owns ranges (vnodes), and that this **is** Cassandra’s sharding. No separate shard manager.

**Time:** 25–30 minutes.

## Say this first

Naive sharding (`hash(key) % N`) reshuffles almost all keys when N changes. **Consistent hashing** places nodes on a ring of tokens in the range of a 64-bit Murmur3 hash. A key maps to a token; walking clockwise finds the primary replica, then the next distinct nodes for RF.

Cassandra assigns **several tokens per node** (vnodes). This cluster uses **4 tokens per node** so you can draw 12 ticks on the board. Production Cassandra 4/5 often uses 16.

**Sharding = partitioning.** There is no extra layer. The unit of distribution is the **partition** (everything sharing the same partition key).

## Lab A — The ring

```powershell
docker exec cassandra-1 nodetool ring
```

Read it as a sorted list of tokens. Each line is “this token is owned by this address”. Because of vnodes, the same IP appears **four times**.

```powershell
docker exec cassandra-1 nodetool status
```

`Tokens = 4` must match. `Owns` is the fraction of the ring (approximate with vnodes).

Optional, more structured:

```powershell
docker exec cassandra-1 nodetool describering lecture
```

This lists **token ranges** and the **endpoint list** for each range in this keyspace (RF=3 → three endpoints per range). That list **is** the replica set for every partition whose token falls in that range.

## Lab B — Hash one partition key to replicas

Pick a username (partition key of `lecture.users`):

```powershell
.\scripts\show-endpoints.ps1 -PartitionKey alice
.\scripts\show-endpoints.ps1 -PartitionKey bob
.\scripts\show-endpoints.ps1 -PartitionKey carol
```

`nodetool getendpoints lecture users alice` prints **three IPs** — the replica set for that partition. Different keys often (not always) have different replica sets.

Do it by hand in cqlsh so students see the CQL side:

```cql
SELECT token(username), username FROM lecture.users;
```

`token()` is the Murmur3 token of the partition key. Sort them mentally onto `nodetool ring`. The first node whose token is **≥** that value (wrapping at max) owns the primary replica; then Cassandra walks for RF-1 more **distinct** nodes.

## Lab C — Application-side tokens (same numbers, from the driver)

```powershell
.\scripts\run-client.ps1 -Demo token
```

The Python driver computes Murmur3, asks cluster metadata for replicas, and executes a QUORUM read. Tokens must match `SELECT token(username)`. Replica IPs must match `getendpoints`.

If the client image is not built yet, the first run takes a minute.

## Lab D — Prove storage follows the ring (infra)

Flush so data is on disk:

```powershell
docker exec cassandra-1 nodetool flush lecture users
docker exec cassandra-2 nodetool flush lecture users
docker exec cassandra-3 nodetool flush lecture users
```

Dump SSTables on each node:

```powershell
.\scripts\dump-sstable.ps1 -Keyspace lecture -Table users -Node 1
.\scripts\dump-sstable.ps1 -Keyspace lecture -Table users -Node 2
.\scripts\dump-sstable.ps1 -Keyspace lecture -Table users -Node 3
```

With RF=3 and three nodes, **every** user partition is replicated to **all three** nodes. That is expected and slightly boring for “different shards”. Call it out honestly:

> On a 3-node cluster with RF=3, every node holds every partition. Sharding still exists (token ranges), but you cannot *lose* a partition by looking at only one node.

To **see** disjoint primary ownership, look at tokens and `getendpoints` anyway — the **primary** replica differs. To see **partial** copies, either:

- Temporarily use RF=2 (lab 04), or  
- Use the 5-node multi-DC cluster where dc2 has RF=2  

For this lab, draw the ring and mark “alice’s primary” vs “bob’s primary” using `getendpoints` order (first address is the natural first replica in SimpleStrategy’s walk — still show all three).

File Explorer path for a node:

```text
.\data\node1\data\lecture\users-<uuid>\
```

That directory **is** the shard fragment stored on that OS. Students should open it.

## Lab E — Composite partition keys (optional 5 minutes)

If you have time, in cqlsh:

```cql
CREATE TABLE IF NOT EXISTS lecture.events (
  tenant_id text,
  bucket int,
  event_id timeuuid,
  payload text,
  PRIMARY KEY ((tenant_id, bucket), event_id)
);

INSERT INTO lecture.events (tenant_id, bucket, event_id, payload)
VALUES ('acme', 1, now(), 'hello');
```

```powershell
docker exec cassandra-1 nodetool getendpoints lecture events acme,1
```

Sharding key is **both** `tenant_id` and `bucket`. That is how you avoid a mega-partition (`tenant_id` alone) — a practical lecture point.

## What is *not* sharding here

- Tables are not shards.  
- Keyspaces are not shards.  
- SSTables are not shards (they are LSM files **inside** a node for a table).  
- Secondary indexes do not change partition placement.

## Board picture

```text
     token -2^63                         +2^63
        |--------- n1 -- n2 -- n1 -- n3 -- n2 -- n3 -- n1 -- n2  ...
                    vnode  vnode

key "alice" --Murmur3--> token T
walk clockwise until RF distinct physical nodes
those nodes store the partition
```

Continue with [04-replication-strategies.md](04-replication-strategies.md).
