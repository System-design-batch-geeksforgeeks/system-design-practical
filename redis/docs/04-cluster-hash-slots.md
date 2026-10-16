# 04 — Redis Cluster hash slots

**Goal:** 16384 slots, three primaries, three replicas. Same key → same slot → same primary.

**Time:** 20 minutes.

**This compose is exclusive.** The script downs the replica/Sentinel stack first.

```powershell
.\scripts\cluster-up-cluster.ps1
```

```powershell
docker exec redis-c1 redis-cli cluster nodes
docker exec redis-c1 redis-cli cluster slots
docker exec redis-c1 redis-cli cluster keyslot user:alice
```

`cluster nodes` shows `master` vs `slave` and slot ranges. This is **sharding**, not Sentinel.

## Client

```powershell
.\scripts\run-client.ps1 -Demo cluster
```

The Python `RedisCluster` client hashes the key, talks to the node that owns the slot, and follows `-MOVED`. Hash tags `{user}:profile` and `{user}:settings` share a slot so a multi-key op can succeed.

## Kill one primary

Pick a node listed as master with slots:

```powershell
docker stop redis-c1
Start-Sleep -Seconds 8
docker exec redis-c2 redis-cli cluster nodes
```

Its replica should become master for those slots (`fail` / `fail?` flags, then a new master). Cluster bus uses port `16379` inside the network (host 17001–17006).

## Teaching correction

If you need HA for a **single** dataset, use Sentinel (or a managed primary). If you need **more memory than one machine** and slot-level failover, use Cluster. Do not say “we put Redis in cluster mode for HA” without saying **slots**.

## Reset back to replica labs

```powershell
.\scripts\reset-cluster.ps1
.\scripts\cluster-up.ps1
```
