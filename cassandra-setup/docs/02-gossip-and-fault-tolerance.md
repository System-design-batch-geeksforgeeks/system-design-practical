# 02 — Gossip protocol and fault tolerance

**Goal:** Show that Cassandra has no cluster manager. Nodes learn about each other by gossip, detect failure with an accrual detector, and keep serving with quorum + hints.

**Time:** 25–35 minutes.

## Say this first

Cassandra copied Amazon Dynamo’s membership design:

- Every node periodically exchanges a small **heartbeat + state digest** with a few peers (gossip).  
- State includes: tokens, DC/rack, schema version, status (`NORMAL`, `JOINING`, `DOWN`, …).  
- Seeds are **not leaders**. They are well-known first contacts so a new node can find the ring.  
- Failure detection is **local and probabilistic** (Phi accrual), not a majority vote of a control plane.

## Lab A — Inspect gossip (healthy cluster)

```powershell
docker exec cassandra-1 nodetool gossipinfo
```

For each endpoint you should see fields like:

| Field | Meaning |
| --- | --- |
| `generation` | Incremented on restart; “this is a new life of this node” |
| `heartbeat` | Monotonic counter; if it stops, others eventually mark the node down |
| `STATUS` | e.g. `NORMAL,<token>` |
| `DC` / `RACK` | From the snitch (`dc1` / `rack1`) |
| `SCHEMA` | Schema UUID; all nodes should match |
| `HOST_ID` | Stable UUID of that JVM’s identity |
| `TOKENS` | Hidden by default; use `nodetool ring` instead |
| `NET_VERSION` / `RPC_READY` | Protocol / native transport |

Compare the **same** command on another node:

```powershell
docker exec cassandra-2 nodetool gossipinfo
```

The views should agree (eventual, usually within a second). That is the point: replicated membership, not a ZooKeeper znode.

Heartbeat live view (run 10 seconds, Ctrl+C):

```powershell
1..5 | ForEach-Object {
  docker exec cassandra-1 nodetool gossipinfo | Select-String -Pattern "heartbeat|STATUS|generation"
  Start-Sleep 2
  Write-Host "----"
}
```

Heartbeats must increase. That is the failure detector’s input.

## Lab B — Gossip in the logs

In a second terminal:

```powershell
.\scripts\watch-gossip.ps1 -Node 1
```

Leave it running. In the first terminal, **stop** node 3 (do not `kill -9` the JVM inside unless you want a messier demo):

```powershell
docker stop cassandra-3
```

Within ~10–40 seconds you should see:

- `nodetool status` on node 1: node 3 becomes `DN` (Down, Normal)  
- Logs: `is now DOWN` / gossip unable to contact that endpoint  

```powershell
docker exec cassandra-1 nodetool status
docker exec cassandra-1 nodetool gossipinfo
```

Mark on the board:

```text
UN = Up + Normal     (healthy member)
DN = Down + Normal   (still a member of the ring, just unreachable)
```

Cassandra does **not** immediately remove a down node. Tokens stay assigned so that when the node returns, it still owns the same ranges. (Removal is a separate operator action: decommission / assassinate / removenode.)

## Lab C — The database still works (tunable consistency)

Keep node 3 down. Open cqlsh on node 1:

```powershell
.\scripts\cqlsh.ps1
```

```cql
CONSISTENCY QUORUM;
INSERT INTO lecture.users (username, email, full_name, city)
VALUES ('grace', 'grace@example.com', 'Grace G', 'Ahmedabad');

SELECT username, city FROM lecture.users WHERE username = 'grace';
```

**Why QUORUM still works:** RF=3, one node down, two replicas are enough for quorum (2 of 3).

Now show the failure mode:

```cql
CONSISTENCY ALL;
SELECT username FROM lecture.users WHERE username = 'alice';
```

This should **fail** (unavailable). All three replicas are required; one is down.

Reset for the rest of the lab:

```cql
CONSISTENCY QUORUM;
```

**Board formula:**

```text
QUORUM = floor(RF/2) + 1
For RF=3, QUORUM=2
Write QUORUM + Read QUORUM  =>  you overlap at least one replica  =>  strong consistency
                           (for that partition, last-write-wins aside)
```

## Lab D — Hinted handoff (infra side of “it still wrote”)

While node 3 is down, you wrote `grace`. Coordinators that cannot reach a replica **store a hint** (if the outage is short) and replay it later.

```powershell
docker exec cassandra-1 ls -lah /var/lib/cassandra/hints
docker exec cassandra-2 ls -lah /var/lib/cassandra/hints
docker exec cassandra-1 nodetool statushandoff
```

You may see hint files named with the down node’s host ID. If the write used a coordinator that *was* a live replica, hints may be on node 1 or 2 only.

Start node 3 again:

```powershell
docker start cassandra-3
```

Wait until it is `UN`:

```powershell
docker exec cassandra-1 nodetool status
```

Watch logs on node 3 and on a node that held hints:

```powershell
docker logs cassandra-1 --since 2m 2>&1 | Select-String -Pattern "hint|Hint"
docker exec cassandra-3 cqlsh -e "CONSISTENCY ONE; SELECT username, city FROM lecture.users WHERE username = 'grace';"
```

Then **flush** node 3 and confirm the row exists as an SSTable on **all three** data dirs (after lab 06 you will know how to dump them):

```powershell
docker exec cassandra-1 nodetool flush lecture users
docker exec cassandra-2 nodetool flush lecture users
docker exec cassandra-3 nodetool flush lecture users
.\scripts\dump-sstable.ps1 -Keyspace lecture -Table users -Node 3
```

Search the dump for `grace`. Replication + hints (or read repair on the SELECT) put it there.

If hints did not fire (write only hit two live replicas and consistency was already satisfied), **read repair** or a later `SELECT` at QUORUM still converges. Mention both mechanisms:

| Mechanism | When |
| --- | --- |
| Hinted handoff | Coordinator wanted to write a replica that was briefly down |
| Read repair | Digest mismatch on a read; coordinator writes the newer data to stale replicas |
| Anti-entropy repair (`nodetool repair`) | Operator job for longer outages / missed hints |

For class, **do not** run a full `nodetool repair` unless you have extra time (it is slow to explain and noisy on tiny data).

## Lab E — Disable gossip (optional, 2 minutes)

This proves gossip is a real subsystem, not a metaphor:

```powershell
docker exec cassandra-2 nodetool disablegossip
docker exec cassandra-2 nodetool statusgossip
docker exec cassandra-1 nodetool status
```

Node 2 will look sick to others after the failure detector catches up. Re-enable **immediately**:

```powershell
docker exec cassandra-2 nodetool enablegossip
```

Wait until everyone is `UN` again before the hashing lab.

## Lab F — TRACE-level gossiper (optional, noisy)

```powershell
docker exec cassandra-1 nodetool setlogginglevel org.apache.cassandra.gms.Gossiper DEBUG
docker logs -f cassandra-1 2>&1 | Select-String -Pattern "Gossiper"
```

Let it run **10 seconds**, then turn it down (DEBUG floods the disk):

```powershell
docker exec cassandra-1 nodetool setlogginglevel org.apache.cassandra.gms.Gossiper INFO
```

Show students one “heartbeat version” line, then stop. Do not lecture over a TRACE firehose.

## What to write on the board

```text
Seed  = bootstrap contact, NOT a leader
Gossip = epidemic membership + liveness
DN    = still owns tokens
Quorum writes survive (RF-1) failures
Hints + read repair + repair  =>  eventual consistency of replicas
```

## Cleanup

Make sure all three nodes are `UN` and gossip is enabled. Continue with [03-consistent-hashing-partitioning.md](03-consistent-hashing-partitioning.md).
