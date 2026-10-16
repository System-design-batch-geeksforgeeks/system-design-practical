# 07 — Lightweight transactions (Paxos) from traces and logs

**Goal:** Show `IF NOT EXISTS` / `IF col = ?` as **linearizable compare-and-set on one partition**, implemented with **Paxos among that partition’s replicas**. Read Prepare / Propose / Commit from tracing and from DEBUG logs.

**Time:** 25–30 minutes.

## Correct the “leader election” story

Ordinary Cassandra writes are **not** linearized. Two coordinators can write the same cell; **last write wins** (client or coordinator timestamp).

Lightweight transactions (LWT, also called CAS) use **Paxos**:

1. **Prepare** — proposer (the coordinator) asks replicas to promise a ballot  
2. **Propose / Accept** — if a majority promised, send the new value  
3. **Commit / Learn** — if a majority accepted, commit the mutation (commitlog + memtable as usual)

Important, because this is often taught wrong:

| Myth | Fact |
| --- | --- |
| LWT elects a cluster leader | **No.** There is no ZooKeeper/Raft primary for the cluster. |
| One node is leader for all keys | **No.** Paxos electorate = **replicas of that partition only**. |
| The proposer is a stable leader | **No.** Cassandra uses **multi-proposer / “raw” Paxos**. Whoever coordinates **this** request is the proposer for **this** round. Another client contacting another node can propose a **newer ballot** and win. |
| LWT works across partitions | **No.** One partition (or a BATCH that stays in one partition). |

So: you **will** see “a coordinator driving consensus”. You will **not** see “the cluster elected node 2 as leader”. If a slide says “leader election”, replace it with **ballot / proposer / majority of replicas**.

Cassandra 5 also has **Accord** for more general transactions; this lecture kit stays on classic LWT, which is what `IF` in CQL still uses.

## Lab A — Unique email (the textbook CAS)

```powershell
.\scripts\cqlsh.ps1
```

```cql
CONSISTENCY QUORUM;
INSERT INTO lecture.unique_emails (email, username, registered_at)
VALUES ('ada@example.com', 'ada', toTimestamp(now())) IF NOT EXISTS;
```

Result includes `[applied] = True`. Run the **same** INSERT again:

```cql
INSERT INTO lecture.unique_emails (email, username, registered_at)
VALUES ('ada@example.com', 'impostor', toTimestamp(now())) IF NOT EXISTS;
```

`[applied] = False` and Cassandra returns the existing row. That is compare-and-set, not “upsert”.

Conditional update:

```cql
UPDATE lecture.accounts SET balance = 90, owner = 'ada'
WHERE account_id = 'acc-1' IF EXISTS;
-- first time: applied false (no row)

INSERT INTO lecture.accounts (account_id, balance, owner) VALUES ('acc-1', 100, 'ada');
UPDATE lecture.accounts SET balance = 90 WHERE account_id = 'acc-1' IF balance = 100;
UPDATE lecture.accounts SET balance = 80 WHERE account_id = 'acc-1' IF balance = 100;
```

The last statement should not apply. Two debit operations cannot both succeed against the same version of `balance`.

## Lab B — TRACE the Paxos rounds

```cql
TRACING ON;
INSERT INTO lecture.unique_emails (email, username, registered_at)
VALUES ('gracehopper@example.com', 'grace', toTimestamp(now())) IF NOT EXISTS;
```

In the trace, look for Paxos/CAS wording, for example:

- Preparing / requesting **promises**  
- Reading existing values to evaluate `IF`  
- **Proposing** an update  
- **Committing** the accepted value  
- Then normal mutation apply (commitlog/memtable)

A failed `IF` still does Prepare (must linearize the read of the condition) and often proposes an empty/no-op so the decision is ordered.

```cql
TRACING OFF;
```

Query the stored trace:

```cql
SELECT source, source_elapsed, activity
FROM system_traces.events
WHERE session_id = <uuid-from-the-trace>
ALLOW FILTERING;
```

(Use the session id cqlsh printed. `ALLOW FILTERING` is fine on this tiny table.)

Count how many distinct `source` IPs participated. It should match the replica set (`getendpoints lecture unique_emails gracehopper@example.com`). Majority (2 of 3) is enough for a round; you will usually see all three on a healthy cluster.

## Lab C — Paxos from Cassandra logs

Dynamic log level (reverts on restart):

```powershell
docker exec cassandra-1 nodetool setlogginglevel org.apache.cassandra.service.paxos DEBUG
docker exec cassandra-2 nodetool setlogginglevel org.apache.cassandra.service.paxos DEBUG
docker exec cassandra-3 nodetool setlogginglevel org.apache.cassandra.service.paxos DEBUG
```

In a side terminal:

```powershell
docker logs -f cassandra-1 2>&1 | Select-String -Pattern "Paxos|CAS|Prepare|Propose|Commit|ballot"
```

Run one LWT in cqlsh. You should see ballot / prepare / propose activity. After 30 seconds, turn it down:

```powershell
docker exec cassandra-1 nodetool setlogginglevel org.apache.cassandra.service.paxos INFO
docker exec cassandra-2 nodetool setlogginglevel org.apache.cassandra.service.paxos INFO
docker exec cassandra-3 nodetool setlogginglevel org.apache.cassandra.service.paxos INFO
```

If 5.0’s default Paxos logging is quiet even at DEBUG (it was reduced in CASSANDRA-19445), **rely on TRACING** — that is the supported teaching signal.

## Lab D — `system.paxos` (in-flight / stored ballots)

```cql
SELECT * FROM system.paxos LIMIT 10;
```

This table holds Paxos state per partition (promises, proposals). It may be empty if rounds completed and were cleaned, or it may show recent keys. If empty, that is OK: success is not “rows forever”, it is “consensus happened”. Combine with traces.

## Lab E — Two coordinators race (no elected leader required)

```powershell
.\scripts\run-client.ps1 -Demo lwt
```

Two threads contact **different** nodes at once, same `IF NOT EXISTS`. Exactly **one** `applied=True`. That is linearizability. If Cassandra had a single cluster leader, you would not need this; if it used last-write-wins, you could get two “wins” or lost updates.

## Lab F — LWT when a replica is down

```powershell
docker stop cassandra-3
```

```cql
CONSISTENCY QUORUM;
INSERT INTO lecture.unique_emails (email, username, registered_at)
VALUES ('while-down@example.com', 'ok', toTimestamp(now())) IF NOT EXISTS;
```

Should still apply: Paxos majority of RF=3 is 2. Then:

```powershell
docker start cassandra-3
```

Wait for `UN` before other labs.

SERIAL vs LOCAL_SERIAL: on a single DC they behave the same. On the multi-DC overlay, `LOCAL_SERIAL` consensus stays in the local DC; `SERIAL` involves all DCs. Mention only if you ran lab 04C.

## Cost (say out loud)

Each LWT is multiple round-trips (prepare + propose + commit) vs one round-trip for a normal write. Use it for **uniqueness and check-and-set**, not for every update.

## Board

```text
Normal write: coordinator --> replicas, LWW timestamps
LWT:          coordinator = Paxos proposer for this round
Electorate:   replicas of this partition
Win condition: majority ballots, not "I am the leader"
IF NOT EXISTS / IF col = v  =>  linearizable CAS
```

Continue with [08-application-vs-infra.md](08-application-vs-infra.md).
