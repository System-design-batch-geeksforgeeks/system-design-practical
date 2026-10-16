# 02 — Replication and persistence

**Goal:** See bytes on disk (AOF) and prove a replica has the same key after a write.

**Time:** 15 minutes.

## Write on primary, read on replica

```powershell
docker exec redis-1 redis-cli SET sensor:1 42
docker exec redis-2 redis-cli GET sensor:1
docker exec redis-1 redis-cli INFO replication
```

`master_repl_offset` and each slave’s offset should be close. This is **asynchronous** replication by default — there is a window where the replica is behind. (WAIT makes the primary block until replicas ack; we mention it, we do not depend on it.)

## Persistence: AOF and RDB

Redis can snapshot (`RDB`) and/or append every write (`AOF`). This compose enables AOF (`--appendonly yes`) and a light `save 60 1`.

```powershell
docker exec redis-1 redis-cli BGSAVE
docker exec redis-1 redis-cli INFO persistence
```

Open File Explorer:

```text
redis\data\redis-1\
```

You should see `dump.rdb` and `appendonlydir\` (Redis 7 multi-part AOF). These are the files a restart replays. **This is not Cassandra SSTables.** Redis is an in-memory dataset with optional durability.

After `BGREWRITEAOF` the AOF is compacted — say that out loud, then:

```powershell
docker exec redis-1 redis-cli BGREWRITEAOF
```

## TTL

```powershell
docker exec redis-1 redis-cli SET temp:1 hello EX 10
docker exec redis-1 redis-cli TTL temp:1
```

Wait 10 seconds, `GET` returns nil. Cache-aside in lab 05 depends on this.

## Honest limit

All three `data/` directories share one SSD. “Durability” here means Redis fsync policy, not a second AZ.
