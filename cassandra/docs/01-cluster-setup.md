# 01 — Bring up the 3-node cluster

**Goal:** One ring, three peers, all `UN`. Then load the lecture schema.

**Time:** 10 minutes of your time, 3–6 minutes of waiting.

## Why three containers on one machine still count as a cluster

Cassandra has no master process. Each container:

- Has its own JVM, commitlog, memtables, and data directory  
- Listens for gossip on port 7000 **inside** the Docker network  
- Owns tokens on the same hash ring  

The Windows host is only the hypervisor. Students should think of `cassandra-1` / `cassandra-2` / `cassandra-3` as three machines in one rack.

## Start

From the `cassandra/` directory in PowerShell:

```powershell
.\scripts\cluster-up.ps1
```

What this does:

1. Creates `.\data\node1`, `node2`, `node3`  
2. Starts **cassandra-1** and waits until CQL answers  
3. Starts **cassandra-2**, which gossips to the seed (`cassandra-1`) and bootstraps  
4. Starts **cassandra-3** the same way  

Sequential start avoids a classic Docker footgun: three nodes all electing themselves as a lone ring.

## Confirm membership

```powershell
.\scripts\cluster-status.ps1
```

You want **three** lines starting with `UN` (Up, Normal) in datacenter `dc1`:

```text
Datacenter: dc1
===============
Status=Up/Down
|/ State=Normal/Leaving/Joining/Moving
--  Address     Load    Tokens  Owns (effective)  Host ID  Rack
UN  172.18.0.2  ...     4       32.x%             ...      rack1
UN  172.18.0.3  ...     4       32.x%             ...      rack1
UN  172.18.0.4  ...     4       32.x%             ...      rack1
```

Addresses are Docker bridge IPs. They will not be `127.0.0.1`. If you see `127.0.0.1`, the node is misconfigured (listen/broadcast address). This compose file uses the container IP (`auto`).

Also check:

```powershell
docker exec cassandra-1 nodetool describecluster
```

`Schema versions` should list **one** UUID with all three hosts under it. Two UUIDs means schema disagreement — wait 10 seconds and retry; if it sticks, see troubleshooting.

## Load schema and sample rows

```powershell
.\scripts\load-schema.ps1
```

Then:

```powershell
.\scripts\cqlsh.ps1
```

```cql
DESCRIBE CLUSTER;
DESCRIBE KEYSPACES;
SELECT * FROM lecture.users;
```

You should see 8 users. Exit cqlsh with `exit`.

Connect through a **different** node to prove there is no single CQL server:

```powershell
.\scripts\cqlsh.ps1 -Node 2
```

```cql
SELECT * FROM lecture.users;
```

Same rows. Any node can coordinate.

## What just happened on disk (preview of the LSM lab)

Open File Explorer:

```text
<data-repo>\data\node1\data\lecture\
<data-repo>\data\node2\data\lecture\
<data-repo>\data\node3\data\lecture\
```

You may **not** see `*-Data.db` yet. Writes are in **memtables** and the **commitlog** until flush. That is the point of lab 06.

Commitlogs are already there:

```text
.\data\node1\commitlog\
```

## Logs of the join (show this on the projector)

```powershell
docker logs cassandra-2 2>&1 | Select-String -Pattern "JOINING|is now UP|Handshaking|Starting to gossip"
```

Typical story:

1. Node 2 starts Gossiper  
2. Handshakes with the seed  
3. Enters `JOINING`, streams token ranges (tiny on first boot)  
4. Moves to `NORMAL`  
5. Other nodes log `is now UP`

## Useful node identity commands

```powershell
docker exec cassandra-1 nodetool info
docker exec cassandra-1 nodetool statusgossip
docker exec cassandra-1 nodetool getseeds
```

`statusgossip` should print `running`.

## Stop / restart / wipe

| Intent | Command |
| --- | --- |
| Stop, keep SSTables | `.\scripts\cluster-down.ps1` |
| Start again with same data | `.\scripts\cluster-up.ps1` |
| Clean slate for the next batch of students | `.\scripts\reset-cluster.ps1` |

After a wipe you must load schema again.

## Troubleshooting

**Only cassandra-1 is UN; 2 and 3 keep restarting**  
`docker logs cassandra-2 --tail 80` — look for `heap` / `OutOfMemory`. Raise Docker RAM.

**`cluster_name` mismatch**  
You mixed leftover `.\data` from an older compose. Reset the cluster.

**Windows bind-mount permission errors**  
Share the drive in Docker Desktop → Settings → Resources → File sharing. Keep the repo on `C:` if possible.

**`nodetool` hangs**  
The node is still starting. Wait; do not Ctrl+C compose.

When three nodes are `UN` and `SELECT * FROM lecture.users` works from node 1 and node 2, go to [02-gossip-and-fault-tolerance.md](02-gossip-and-fault-tolerance.md).
