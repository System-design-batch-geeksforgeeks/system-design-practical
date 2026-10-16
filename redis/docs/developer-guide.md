# Developer guide — Redis (perspective 3)

Talk to a **primary** (or Sentinel, or Cluster-aware client). Commands are the API. Python: `redis-py`. Java: **Jedis**.

Docker: `redis-1:6379`. Host: `localhost:6379` (replicas 6380/6381).

## What you get back

| Command / API | Return |
| --- | --- |
| `SET key val EX 15` | `True` / `OK` |
| `GET` | string or `None` |
| `PUBLISH` | number of subscribers **currently** listening |
| `XADD` | stream ID `1700000000000-0` |
| `XREADGROUP` | list of (id, fields); empty if none |
| Cluster `SET` | may throw `MOVED` unless the client is cluster-aware |

## Walkthroughs

```powershell
.\scripts\run-client.ps1 -Demo cache
.\scripts\run-client.ps1 -Demo pubsub
.\scripts\run-client.ps1 -Demo streams
.\scripts\run-client.ps1 -Demo commands
.\scripts\run-client.ps1 -Demo commands -Lang java
.\scripts\run-client.ps1 -Demo cache -Lang java
```

`commands` is a guided SET/GET/INCR/HSET/TTL. `cache` is cache-aside with expire.

## Minimal Java (Jedis)

```java
try (Jedis j = new Jedis("redis-1", 6379)) {
  j.setex("session:dev", 120, "token-abc");
  String v = j.get("session:dev");
  j.hset("product:42", Map.of("name", "Widget", "price", "9.99"));
}
```

Cluster: `new JedisCluster(new HostAndPort("redis-c1", 6379))` — hashes slots client-side.

Sentinel: `JedisSentinelPool("lecture-primary", Set.of("sentinel-1:26379", ...))`.

## Pitfalls

- Do not use pub/sub as a durable work queue — use Streams (or Kafka).
- `KEYS *` blocks the server. `SCAN` instead.
- Writes on a replica error `READONLY`.
- Hardcoding `redis-1` after Sentinel failover is the classic outage.
