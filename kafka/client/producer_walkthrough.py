"""Producer walkthrough: send keyed records, print RecordMetadata (partition, offset)."""
from kafka import KafkaProducer

BOOTSTRAP = ["kafka-1:9092", "kafka-2:9092", "kafka-3:9092"]
TOPIC = "lecture-events"

producer = KafkaProducer(
    bootstrap_servers=BOOTSTRAP,
    key_serializer=lambda k: k.encode(),
    value_serializer=lambda v: v.encode(),
    acks="all",
    retries=3,
)

print("=== send 6 records; user-alice should stick to one partition ===")
for i in range(6):
    key = "user-alice" if i % 2 == 0 else f"user-{i}"
    meta = producer.send(
        TOPIC,
        key=key,
        value=f"py-walkthrough-{i}",
        headers=[("source", b"python-walkthrough")],
    ).get(timeout=20)
    print(
        f"  key={key:12} partition={meta.partition} offset={meta.offset} ts={meta.timestamp}"
    )

producer.flush()
producer.close()
print("RecordMetadata.offset is the log index a consumer will see for this partition.")
print("send() is async until .get() / callback; flush() before process exit.")
