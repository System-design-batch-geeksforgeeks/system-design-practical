# 05 — Query routing and the coordinator node

**Goal:** Show that the client talks to **one** node (the coordinator). That node finds replicas from the token map, sends mutations/reads, waits for CL, and replies. Drivers can prefer a replica as coordinator (token-aware).

**Time:** 25 minutes.

## Say this first

```text
Client  -->  Coordinator (any node with CQL port)  -->  replica set for that partition
```

The coordinator is **not** a elected leader. It is “whichever node received this request”. The next request may use a different coordinator.

## Lab A — Tracing a write (the whole path in one screen)

Connect to **node 1**:

```powershell
.\scripts\cqlsh.ps1 -Node 1
```

```cql
TRACING ON;
CONSISTENCY QUORUM;
INSERT INTO lecture.users (username, email, full_name, city)
VALUES ('heidi', 'heidi@example.com', 'Heidi H', 'Surat');
```

cqlsh prints a trace table. Read it **in order**. You should be able to narrate:

1. Parse / prepare the statement  
2. Determine replicas for the partition token  
3. Send mutation to replica addresses (often including itself)  
4. Append **commitlog** + put into **memtable** on each replica  
5. Wait until QUORUM replies  
6. Return to client  

Look for phrases like `Determining replicas for mutation`, `Sending mutation to`, `Mutation applied locally`, `Processing response`. Exact wording varies slightly by 5.0 patch level — the **shape** is what you teach.

Note the `source` column: that is which node executed that step. Coordinator steps show node 1’s IP; replica applies show other IPs.

```cql
TRACING OFF;
```

## Lab B — Tracing a read

```cql
TRACING ON;
CONSISTENCY QUORUM;
SELECT username, city FROM lecture.users WHERE username = 'heidi';
```

Narrate:

1. Coordinator computes token → replica set  
2. Sends data request to one replica, **digest** requests to others (typical QUORUM read)  
3. May merge memtable + SSTables (`Executed single-partition query`, bloom filter, partition index)  
4. If digests disagree → full read repair  
5. Return row  

This is both **routing** and a preview of the **read path** in lab 06.

## Lab C — Same query, different coordinator

Exit cqlsh. Connect to node 2:

```powershell
.\scripts\cqlsh.ps1 -Node 2
```

```cql
TRACING ON;
SELECT username, city FROM lecture.users WHERE username = 'heidi';
```

The coordinator IP in the trace header / first rows should be **node 2**. Replicas stay the same (`getendpoints`). Node 2 **forwards** if it is not a replica (with RF=3 and 3 nodes it *is* a replica — every node is). Call that out.

To see forwarding, use the RF=1 keyspace from lab 04 if you still have it, or create:

```cql
CREATE KEYSPACE IF NOT EXISTS route_demo
  WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 1};
CREATE TABLE IF NOT EXISTS route_demo.kv (k text PRIMARY KEY, v text);
INSERT INTO route_demo.kv (k, v) VALUES ('pin', 'x');
```

```powershell
docker exec cassandra-1 nodetool getendpoints route_demo kv pin
```

Connect **cqlsh to a node that is not that IP**, TRACE a SELECT. You will see the coordinator send the read to the owning replica. Drop `route_demo` afterwards if you want a clean cluster.

## Lab D — `system_traces` (traces are data)

Traces live in Cassandra itself (TTL ~24h):

```cql
SELECT session_id, coordinator, duration, request
FROM system_traces.sessions
LIMIT 5;

SELECT session_id, source, source_elapsed, activity
FROM system_traces.events
LIMIT 30;
```

For a lecture you can `SHOW SESSION <uuid>` in cqlsh after a traced query.

## Lab E — Token-aware vs round-robin drivers

```powershell
.\scripts\run-client.ps1 -Demo coordinator
.\scripts\run-client.ps1 -Demo coordinator-rr
```

- **Token-aware:** almost all coordinators for `alice` are in `alice`’s replica set (here, all three nodes, so this is weaker — still explain the policy).  
- **Round-robin:** coordinators rotate across contact points.

To make token-aware **visibly** skip a non-replica, use RF=1 `route_demo` and point the Python script at that table (or narrate with `getendpoints` + RF=1).

Token-aware saves a network hop: the node that receives CQL is already a replica, so “send mutation to self” is local.

## Lab F — Speculative retry / CL (verbal + one demo)

At `CL=ONE` the coordinator returns after the first replica. At `QUORUM` it waits for two. Re-run the INSERT trace with:

```cql
CONSISTENCY ONE;
TRACING ON;
INSERT INTO lecture.users (username, city) VALUES ('heidi', 'Surat');
```

Fewer replica waits in the trace. Then set `CONSISTENCY QUORUM` again for the rest of the day.

## Board

```text
Any node can be coordinator
Coordinator = request router + CL waiter + result merger
Replicas determined by (keyspace strategy, snitch, token of partition key)
Driver token-aware: try to make coordinator ∈ replica set
```

Continue with [06-lsm-tree-storage.md](06-lsm-tree-storage.md).
