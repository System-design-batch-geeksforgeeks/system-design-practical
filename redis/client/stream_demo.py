"""Redis Streams consumer group: two workers share the stream (competing consumers)."""
import redis

r = redis.Redis(host="redis-1", port=6379, decode_responses=True)
STREAM = "lecture-orders"
GROUP = "packers"

r.delete(STREAM)
for i in range(6):
    r.xadd(STREAM, {"order": str(i), "sku": f"sku-{i}"})

try:
    r.xgroup_create(STREAM, GROUP, id="0-0", mkstream=True)
except redis.ResponseError as exc:
    if "BUSYGROUP" not in str(exc):
        raise

print("=== XREADGROUP worker-a then worker-b ===")
for worker in ("worker-a", "worker-b"):
    batch = r.xreadgroup(GROUP, worker, {STREAM: ">"}, count=3)
    print(f"{worker} claimed: {batch}")
    if batch:
        for _stream, entries in batch:
            for msg_id, _fields in entries:
                r.xack(STREAM, GROUP, msg_id)

pending = r.xpending(STREAM, GROUP)
print(f"pending after ack: {pending}")
print("Streams are a log. Pub/sub is not. Consumer groups are Kafka-like, not identical.")
