"""Cache-aside: app reads Redis first, then a fake DB, then SET with TTL."""
import time

import redis

r = redis.Redis(host="redis-1", port=6379, decode_responses=True)

FAKE_DB = {"user:dana": "Dana from origin DB"}


def get_user(key: str) -> str:
    cached = r.get(key)
    if cached is not None:
        print(f"HIT  {key} -> {cached}")
        return cached
    print(f"MISS {key} — loading origin")
    value = FAKE_DB[key]
    r.set(key, value, ex=15)
    print(f"SET  {key} EX 15")
    return value


print("=== cache-aside ===")
get_user("user:dana")
get_user("user:dana")
ttl = r.ttl("user:dana")
print(f"TTL remaining: {ttl}s")
print("Sleeping 16s so the key expires...")
time.sleep(16)
get_user("user:dana")
print("Redis is not the source of truth. TTL is the contract.")
