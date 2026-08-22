# 04 — Replication and replication strategies

**Goal:** Show that replication is “how many copies, placed how”. Contrast `SimpleStrategy` vs `NetworkTopologyStrategy`, and show RF on disk.

**Time:** 20 minutes (3-node only) + 20 minutes optional multi-DC.

## Replication is per keyspace, not per cluster

```cql
DESCRIBE KEYSPACE lecture;
```

You should see:

```text
replication = {'class': 'SimpleStrategy', 'replication_factor': '3'}
```

Every table in `lecture` inherits that. Different keyspaces on the same cluster can have different strategies.

## Lab A — RF=3 on three nodes (every node has every partition)

You already flushed `lecture.users` in lab 03. Pick a key:

```powershell
docker exec cassandra-1 nodetool getendpoints lecture users alice
```

Three addresses = RF 3.

Dump each node and grep for `alice` (PowerShell):

```powershell
1..3 | ForEach-Object {
  Write-Host "==== node $_ ===="
  docker exec "cassandra-$_" sh -c "ls /var/lib/cassandra/data/lecture/users-*/*Data.db" 
}
```

Then:

```powershell
.\scripts\dump-sstable.ps1 -Keyspace lecture -Table users -Node 1
```

The JSON contains `"alice"` (and the other users). Repeat for node 2 and 3 — same partition keys. **SimpleStrategy RF=3 with 3 nodes ⇒ full copies everywhere.**

## Lab B — Change RF live (careful, teaching-only)

Create a **separate** keyspace so you do not wreck the rest of the lecture:

```cql
CREATE KEYSPACE IF NOT EXISTS rf_demo
  WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 1};

CREATE TABLE rf_demo.kv (
  k text PRIMARY KEY,
  v text
);

INSERT INTO rf_demo.kv (k, v) VALUES ('only-once', 'rf1');
```

```powershell
docker exec cassandra-1 nodetool getendpoints rf_demo kv only-once
```

**One** IP. Flush all nodes and dump: the row exists as an SSTable on **that one** node only (the others may have empty table dirs or no `only-once`).

Raise RF (this does **not** magically copy old data):

```cql
ALTER KEYSPACE rf_demo
  WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 3};
```

```powershell
docker exec cassandra-1 nodetool getendpoints rf_demo kv only-once
```

Now three endpoints are *responsible*, but the two new replicas are **empty** until streaming:

```powershell
docker exec cassandra-1 nodetool rebuild
```

On a tiny lecture cluster `rebuild` / `repair` can work; if it is slow, say:

> Changing RF updates the **map**. Making bytes appear on new replicas requires **streaming** (`rebuild` of a DC, or `repair`). Operators forget this in production.

For time, you can skip `rebuild` and only show `getendpoints` changing. Do not leave `rf_demo` at RF=3 unrepaired if you will demo reads at `ALL` later — those reads can fail or miss. Drop it when done:

```cql
DROP KEYSPACE IF EXISTS rf_demo;
```

## SimpleStrategy vs NetworkTopologyStrategy

| | SimpleStrategy | NetworkTopologyStrategy (NTS) |
| --- | --- | --- |
| Config | one integer RF | RF **per datacenter** |
| Placement | walk the ring, ignore DC/rack | satisfy each DC’s RF; prefer different racks |
| Production | no | yes, even for one DC |
| This kit | default `lecture` keyspace | optional 5-node overlay |

Why NTS with a single DC? Adding `dc2` later is an `ALTER KEYSPACE`, not a rewrite of placement rules.

Snitch (`GossipingPropertyFileSnitch`) supplies `dc1`/`dc2` and `rack1`. Without NTS, those labels do not change replica choice.

## Lab C — Optional multi-DC (same laptop)

Needs ~8 GB Docker RAM. From a **healthy 3-node** cluster:

```powershell
.\scripts\cluster-up-multidc.ps1
```

Wait until **five** `UN` lines appear, two of them under `Datacenter: dc2`.

Load:

```powershell
Get-Content -Raw .\cql\02-nts-keyspace.cql | docker exec -i cassandra-1 cqlsh
```

```powershell
docker exec cassandra-1 nodetool status
docker exec cassandra-1 nodetool describering lecture_nts
docker exec cassandra-1 nodetool getendpoints lecture_nts users alice
```

You should see **5** replicas (3 in dc1 + 2 in dc2), matching:

```text
'dc1': 3, 'dc2': 2
```

Consistency levels that become interesting:

```cql
CONSISTENCY LOCAL_QUORUM;
SELECT * FROM lecture_nts.users WHERE username = 'alice';

CONSISTENCY EACH_QUORUM;
SELECT * FROM lecture_nts.users WHERE username = 'alice';
```

- `LOCAL_QUORUM` — quorum **in the coordinator’s DC** (fast, survives the other DC being down).  
- `EACH_QUORUM` — quorum in **every** DC (write is slower; both DCs must acknowledge).  
- `QUORUM` — majority of **all** replicas (here majority of 5 = 3), which can be satisfied without touching dc2. That surprise is worth a board note.

Stop both dc2 nodes and show `LOCAL_QUORUM` still working if you coordinate in dc1, while `EACH_QUORUM` fails.

When finished with this lab you can leave dc2 running or:

```powershell
docker stop cassandra-4 cassandra-5
```

Keep `lecture` (SimpleStrategy) as the default for remaining labs.

## Tunable consistency (board)

```text
Write CL + Read CL overlap  =>  "strong" for that read
CL.ONE     = fastest, stale reads possible
CL.QUORUM  = usual default for this lecture
CL.ALL     = no tolerance of a down replica
LOCAL_*    = DC-aware (needs NTS)
```

Last-write-wins timestamps still apply for **ordinary** mutations. LWT is the exception (lab 07).

Continue with [05-query-routing-coordinator.md](05-query-routing-coordinator.md).
