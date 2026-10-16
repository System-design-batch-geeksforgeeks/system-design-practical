# Developer guide — Cassandra (perspective 3)

CQL is the application contract. The Java driver (`java-driver-core`) and Python `cassandra-driver` speak the **native protocol** to contact points. You do **not** implement gossip.

Contact points in Docker: `cassandra-1,cassandra-2,cassandra-3` port **9042**. Host: `localhost:9042` (node 1), `9043`, `9044`.

Keyspace `lecture`, table `users (username PK, email, full_name, city)`.

## What you get

| You call | You get |
| --- | --- |
| `session.execute("INSERT ...")` | void / `ResultSet` with execution info (coordinator, tried hosts, queried CL) |
| `SELECT ... WHERE username=?` | 0–1 row (PK lookup); need ALLOW FILTERING for non-key (don’t) |
| `ConsistencyLevel.QUORUM` | coordinator waits for RF/2+1 replica acks |
| Token-aware policy | coordinator is often a replica for that token |
| `INSERT ... IF NOT EXISTS` | `[applied] true/false` — LWT, not a unique index |

## Walkthroughs

Python (existing concept demos + CRUD):

```powershell
.\scripts\run-client.ps1 -Demo crud
.\scripts\run-client.ps1 -Demo token
.\scripts\run-client.ps1 -Demo coordinator
.\scripts\run-client.ps1 -Demo lwt
```

Java:

```powershell
.\scripts\run-client.ps1 -Demo crud -Lang java
.\scripts\run-client.ps1 -Demo token -Lang java
```

`crud` inserts `dev-alice`, selects her back, prints **coordinator host** from execution info. That is the app-visible footprint of routing.

## Minimal Java

```java
CqlSession session = CqlSession.builder()
    .addContactPoint(new InetSocketAddress("cassandra-1", 9042))
    .withLocalDatacenter("dc1")
    .build();
session.execute(
    SimpleStatement.builder("INSERT INTO lecture.users (username, city) VALUES (?, ?)")
        .addPositionalValues("dev-alice", "delhi")
        .setConsistencyLevel(DefaultConsistencyLevel.QUORUM)
        .build());
Row row = session.execute("SELECT city FROM lecture.users WHERE username = 'dev-alice'").one();
session.close();
```

Prepared statements belong in real services (bind markers, not string concat).

## Rules that bite developers

- Model **queries**, not entities. Partition key = what you always filter on.
- `QUORUM` with RF=3 survives one down node; `ALL` does not.
- LWT is for uniqueness/CAS, not for “transactions across partitions.”
- The driver metadata (token map) must see the same DC name as `GossipingPropertyFileSnitch` (`dc1` here).
