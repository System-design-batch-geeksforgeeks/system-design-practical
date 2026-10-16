# Internals in depth — Dgraph

Distributed graph: **posting lists** sharded as **tablets**, coordinated by **Zero**, stored on **Alphas**, consensus via **Raft** (when RF>1).

## 1. Data model

A graph is predicates on UIDs. `follows` is a predicate whose values are UIDs (list). `@reverse` maintains `~follows`. `@index(exact)` builds a token index so `eq(name, "Alice")` is not a full scan. `@upsert` on `email` is an index used by upsert blocks (if-match UID).

Storage is **posting lists**: for each (entity, predicate) a list of values/UIDs with timestamps (MVCC). Mutations add deltas; compaction merges.

## 2. Zero vs Alpha

**Zero:** cluster membership, UID timestamps, **tablet → group** assignment, shard moves. Not the query engine. HTTP `:6080/state` dumps groups/tablets.

**Alpha:** serve DQL/GraphQL, store tablets for its group, propose Raft entries if replicated.

`--replicas=1` in this kit: **one copy per tablet**. Killing an Alpha can hide predicates. Production: 3 Alphas `--replicas=3` (Raft per group).

## 3. Query execution

DQL parse → hop across predicates (`follows { follows }`) is nested posting-list reads, possibly **fan-out to other Alphas** if tablets live elsewhere. GraphQL is compiled to DQL. pydgraph uses **gRPC :9080**.

## 4. Transactions

MVCC timestamps from Zero. Upsert query+mutation in one request is optimistic: if the query UID set changed, retry. Not Cassandra LWT; not SQL SERIALIZABLE across the whole graph.

## 5. Tablet files and LSM-ish compaction

Alphas keep posting lists in **Badger** (LSM): memtable → value log / SST-like tables under `data/alphaN/p`. Mutations are deltas with commit timestamps. Compaction merges versions; discard below a GC watermark. Indexes (`eq`, `hash`, `fulltext`) are extra posting lists keyed by token, not a SQL B-tree.

Zero’s WAL/state is under `data/zero`. `/state` JSON is the operator view of **groups → tablets**.

## 6. Raft (only when RF>1)

Each **group** (set of Alphas sharing the same tablets) is a Raft group: leader appends mutations, followers replicate the WAL. Leader election is **per group**, not a single cluster leader for queries. This kit is RF=1: there is no Raft majority to elect — killing the Alpha that owns a tablet loses that predicate until it returns. That is the honest demo in lab 03.
