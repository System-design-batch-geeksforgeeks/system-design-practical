"""Slot-aware Redis Cluster client. Same key always hashes to the same slot/node."""
import redis
from redis.crc import key_slot

r = redis.RedisCluster(
    host="redis-c1",
    port=6379,
    decode_responses=True,
    require_full_coverage=True,
)

print("=== cluster nodes the client sees ===")
for node in r.get_nodes():
    print(f"  {node.name} {node.server_type}")

print("=== same key -> same slot ===")
for key in ("user:alice", "user:alice", "user:bob", "{user}:profile", "{user}:settings"):
    slot = key_slot(key.encode())
    node = r.get_node_from_key(key)
    r.set(key, f"via-{node.name}")
    print(f"  {key:18} slot={slot:5} node={node.name}")

print("Hash tags {user} keep related keys on one slot (one primary).")
print("This is sharding. Sentinel is not this — Sentinel keeps one primary.")
