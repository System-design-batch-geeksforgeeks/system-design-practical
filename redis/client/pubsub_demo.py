"""One publisher, two subscribers on the same channel. Pub/sub is fire-and-forget."""
import threading
import time

import redis

CHANNEL = "lecture.events"


def subscriber(name: str) -> None:
    r = redis.Redis(host="redis-1", port=6379, decode_responses=True)
    pubsub = r.pubsub()
    pubsub.subscribe(CHANNEL)
    pubsub.get_message(timeout=1)  # subscription ack
    for _ in range(3):
        msg = pubsub.get_message(timeout=5)
        if msg and msg["type"] == "message":
            print(f"{name} got: {msg['data']}")


t1 = threading.Thread(target=subscriber, args=("sub-A",), daemon=True)
t2 = threading.Thread(target=subscriber, args=("sub-B",), daemon=True)
t1.start()
t2.start()
time.sleep(0.5)

pub = redis.Redis(host="redis-1", port=6379, decode_responses=True)
for i in range(3):
    n = pub.publish(CHANNEL, f"tick-{i}")
    print(f"published tick-{i} to {n} subscriber(s)")
    time.sleep(0.3)

t1.join(timeout=8)
t2.join(timeout=8)
print("Pub/sub does not store messages. Late subscribers miss history. Use Streams for that.")
