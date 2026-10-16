"""Manual vs auto offset commit. Uncommitted work is redelivered after a crash."""
from kafka import KafkaConsumer, KafkaProducer, TopicPartition

BOOTSTRAP = ["kafka-1:9092", "kafka-2:9092", "kafka-3:9092"]
TOPIC = "lecture-events"
GROUP = "lecture-commit"

producer = KafkaProducer(bootstrap_servers=BOOTSTRAP, value_serializer=lambda v: v.encode())
producer.send(TOPIC, value="commit-demo-1")
producer.send(TOPIC, value="commit-demo-2")
producer.flush()

print("=== auto-commit consumer (enable_auto_commit=True) ===")
auto = KafkaConsumer(
    TOPIC,
    bootstrap_servers=BOOTSTRAP,
    group_id=GROUP + "-auto",
    auto_offset_reset="earliest",
    enable_auto_commit=True,
    consumer_timeout_ms=5000,
)
for msg in auto:
    print(f"  auto got {msg.value.decode()} p={msg.partition} off={msg.offset}")
auto.close()

print("=== manual commit: read one, do not commit, close ===")
manual = KafkaConsumer(
    TOPIC,
    bootstrap_servers=BOOTSTRAP,
    group_id=GROUP + "-manual",
    auto_offset_reset="earliest",
    enable_auto_commit=False,
    consumer_timeout_ms=5000,
)
first = next(iter(manual))
print(f"  saw {first.value.decode()} offset={first.offset} and crashed without commit")
tp = TopicPartition(TOPIC, first.partition)
manual.close()

print("=== same group, new process: should redeliver ===")
again = KafkaConsumer(
    TOPIC,
    bootstrap_servers=BOOTSTRAP,
    group_id=GROUP + "-manual",
    auto_offset_reset="earliest",
    enable_auto_commit=False,
    consumer_timeout_ms=5000,
)
redelivered = next(iter(again))
print(f"  redelivered {redelivered.value.decode()} offset={redelivered.offset}")
again.commit()
again.close()
print("Offsets live in the __consumer_offsets topic, not in the client process.")
