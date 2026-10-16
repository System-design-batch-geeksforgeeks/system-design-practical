# 03 — Sentinel failover

**Goal:** Kill the primary. Sentinels elect a new one. Clients that talk to Sentinel follow.

**Time:** 20 minutes.

## Teaching correction first

Sentinel does **not** shard. After failover you still have **one keyspace** and **one writable primary**.

## Start the overlay

```powershell
.\scripts\cluster-up-sentinel.ps1
```

Confirm:

```powershell
docker exec sentinel-1 redis-cli -p 26379 SENTINEL get-master-addr-by-name lecture-primary
docker exec sentinel-1 redis-cli -p 26379 SENTINEL sentinels lecture-primary
```

Quorum is **2** of 3 Sentinels (`down-after-milliseconds 5000`).

## Failover

In a second window, watch:

```powershell
docker logs -f sentinel-1
```

Then:

```powershell
docker stop redis-1
```

Within ~15 seconds:

```powershell
docker exec sentinel-1 redis-cli -p 26379 SENTINEL get-master-addr-by-name lecture-primary
```

The IP/hostname should now be `redis-2` or `redis-3`. Check the winner:

```powershell
docker exec redis-2 redis-cli INFO replication
docker exec redis-3 redis-cli INFO replication
```

One of them is `role:master`. Writes go there:

```powershell
docker exec redis-2 redis-cli SET after-failover 1
docker exec redis-3 redis-cli GET after-failover
```

(Use whichever node is primary.)

## Bring the old primary back

```powershell
docker start redis-1
Start-Sleep -Seconds 5
docker exec redis-1 redis-cli INFO replication
```

Sentinel tells the old primary to become a **replica**. You should see `role:slave`.

## Honest limit

`docker stop` is a clean process death, not a split network. We are not demonstrating split-brain fencing beyond Sentinel’s quorum.
