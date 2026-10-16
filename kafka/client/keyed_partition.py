"""Same key always lands on the same partition. Partitions, not topics, are the unit of parallelism."""
from kafka import KafkaProducer

BOOTSTRAP = ["kafka-1:9092", "kafka-2:9092", "kafka-3:9092"]
TOPIC = "lecture-events"

producer = KafkaProducer(
    bootstrap_servers=BOOTSTRAP,
    key_serializer=lambda k: k.encode(),
    value_serializer=lambda v: v.encode(),
    acks="all",
)

print("=== keyed produce (user-alice should stick to one partition) ===")
for i in range(6):
    key = "user-alice" if i % 2 == 0 else f"user-{i}"
    meta = producer.send(TOPIC, key=key, value=f"event-{i}").get(timeout=15)
    print(f"  key={key:12} partition={meta.partition} offset={meta.offset} broker={meta.topic}")

producer.flush()
print("Consumers in one group share partitions. More partitions than consumers = idle partitions.")
