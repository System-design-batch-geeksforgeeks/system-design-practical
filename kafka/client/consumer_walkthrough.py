"""Consumer walkthrough: subscribe, poll, print records, commitSync analogue (auto-commit on)."""
from kafka import KafkaConsumer

BOOTSTRAP = ["kafka-1:9092", "kafka-2:9092", "kafka-3:9092"]
TOPIC = "lecture-events"
GROUP = "lecture-dev-python"

consumer = KafkaConsumer(
    TOPIC,
    bootstrap_servers=BOOTSTRAP,
    group_id=GROUP,
    auto_offset_reset="earliest",
    enable_auto_commit=False,
    consumer_timeout_ms=8000,
    key_deserializer=lambda k: k.decode() if k else None,
    value_deserializer=lambda v: v.decode() if v else None,
)

print(f"subscribed {TOPIC} group={GROUP} (poll drives heartbeats — no poll, you leave the group)")
n = 0
for rec in consumer:
    hdrs = [(h[0], h[1]) for h in (rec.headers or [])]
    print(
        f"  {rec.topic}-{rec.partition}@{rec.offset} key={rec.key} value={rec.value} headers={hdrs}"
    )
    n += 1
    if n >= 8:
        break

if n:
    consumer.commit()
    print(f"commitSync equivalent: committed {n} records for {GROUP}")
else:
    print("no records in 8s — run producer walkthrough first")
consumer.close()
print("Commit stores (group, topic, partition) → offset in __consumer_offsets, not in this process.")
