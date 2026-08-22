# 08 — Same request: application path vs infrastructure path

**Goal:** One SELECT/INSERT followed **all the way** from driver to SSTable. Use this as a recap so the lecture is not a pile of disconnected demos.

**Time:** 15 minutes.

## The map

```text
APPLICATION                         INFRASTRUCTURE
---------                           --------------
1. App builds CQL                   5. Gossip already told every node the token map
2. Driver picks coordinator         6. Coordinator hashes partition key (Murmur3)
   (token-aware vs round-robin)     7. Replication strategy picks replica IPs
3. Native protocol to :9042         8. Mutations/reads sent on internode (7000)
4. Client waits for result          9. Each replica: commitlog + memtable
                                    10. Later: SSTable files under /var/lib/cassandra
                                    11. Read: merge memtable + SSTables
                                    12. CL met? coordinator replies
```

LWT inserts extra steps 6b–6d: Paxos prepare/propose/commit **before** the ordinary mutation is safe to apply.

## Script (run as a single narrative)

### 1. Application: token-aware insert

```powershell
.\scripts\run-client.ps1 -Demo token
```

Leave the `alice` line on screen (token + replica IPs + coordinator).

### 2. Same token from CQL

```cql
SELECT token(username), username FROM lecture.users WHERE username = 'alice';
```

Numbers match.

### 3. Same replicas from the ring

```powershell
docker exec cassandra-1 nodetool getendpoints lecture users alice
```

IPs match the driver.

### 4. Coordinator routing from TRACE

```cql
TRACING ON;
CONSISTENCY QUORUM;
SELECT username, city FROM lecture.users WHERE username = 'alice';
TRACING OFF;
```

Point at “send to replica X / Y”.

### 5. Infra: bytes on disk

```powershell
docker exec cassandra-1 nodetool flush lecture users
.\scripts\dump-sstable.ps1 -Keyspace lecture -Table users -Node 1
```

Open Explorer: `.\data\node1\data\lecture\users-*`. That folder **is** alice’s partition (and others this node stores) in LSM form.

### 6. Membership still gossip, not a load balancer

```powershell
docker exec cassandra-1 nodetool gossipinfo
```

If you stopped a replica, TRACE would show fewer live targets and QUORUM might still succeed (lab 02).

## Two-column cheat for Q&A

| Student question | Where to look |
| --- | --- |
| Why did this query hit node 2? | Driver policy + coordinator; TRACE `source` |
| Where is alice stored? | `getendpoints` + `.\data\node*\data\lecture\users-*` |
| Why is the file missing? | Not flushed; still memtable + commitlog |
| Why two files for one row? | LSM: two flushes, not compacted yet |
| Why applied=false? | LWT condition; not a coordinator crash |
| Why is the node DN but still “in the cluster”? | Gossip failure detection ≠ token remapping |

## Optional homework for students

1. Insert a new user from cqlsh on node 3.  
2. Without using `SELECT`, predict replicas with `token()` + `nodetool ring`.  
3. Confirm with `getendpoints`.  
4. Flush and find the username in `sstabledump` on each replica.  
5. Run an `IF NOT EXISTS` and paste the TRACE Paxos lines.

That is the whole course in five commands.
