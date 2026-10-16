# 05 — Client usage: cache-aside, pub/sub, streams

**Goal:** Three application patterns that are *not* “just SET/GET”.

**Time:** 20 minutes.

Replica stack must be up (`cluster-up` + `load-data`). Cluster demo needs `cluster-up-cluster`.

## Cache-aside

```powershell
.\scripts\run-client.ps1 -Demo cache
```

The process is: `GET` → miss → load fake DB → `SET` with TTL → hit → expire → miss again. **Redis is not the source of truth.** The 15-second TTL is the contract.

## Pub/sub

```powershell
.\scripts\run-client.ps1 -Demo pubsub
```

One publisher, two subscribers, both receive `tick-0..2`. If a subscriber is late, Redis does **not** replay. `PUBLISH` returns the number of subscribers that were listening *now*.

## Streams

```powershell
.\scripts\run-client.ps1 -Demo streams
```

`XADD` appends to a log. `XREADGROUP` lets **worker-a** and **worker-b** split messages (competing consumers), then `XACK`. This is closer to a Kafka consumer group than to pub/sub — still not Kafka (no partitions, different durability story).

## What to say if someone conflates them

| Tool | Durable? | Competing consumers? |
| --- | --- | --- |
| Cache `SET/GET` | Optional (AOF) | N/A — it’s a KV |
| Pub/sub | No | Fan-out to current subscribers |
| Streams | Yes (the stream is a key) | Yes, via groups |
