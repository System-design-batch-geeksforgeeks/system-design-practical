"""Command walkthrough: SET/GET/INCR/HASH/TTL — what each call returns."""
import redis

r = redis.Redis(host="redis-1", port=6379, decode_responses=True)
print("PING", r.ping())
print("SET", r.set("dev:counter", 0, ex=60))
print("INCR", r.incr("dev:counter"))
print("GET", r.get("dev:counter"), "TTL", r.ttl("dev:counter"))
print("HSET", r.hset("dev:user", mapping={"name": "Ada", "role": "dev"}))
print("HGETALL", r.hgetall("dev:user"))
print("ENCODING counter", r.object("encoding", "dev:counter"))
print("Returns are native types, not SQL rows. TTL is the cache contract.")
