"""Two consumers, one group: they split partitions (competing consumers)."""
import threading
import time

from kafka import KafkaConsumer, KafkaProducer

BOOTSTRAP = ["kafka-1:9092", "kafka-2:9092", "kafka-3:9092"]
TOPIC = "lecture-events"
GROUP = "lecture-packers"

producer = KafkaProducer(
    bootstrap_servers=BOOTSTRAP,
    value_serializer=lambda v: v.encode(),
)
for i in range(12):
    producer.send(TOPIC, value=f"job-{i}")
producer.flush()


def run_worker(name: str) -> None:
    consumer = KafkaConsumer(
        TOPIC,
        bootstrap_servers=BOOTSTRAP,
        group_id=GROUP,
        auto_offset_reset="earliest",
        enable_auto_commit=True,
        consumer_timeout_ms=8000,
    )
    seen = []
    for msg in consumer:
        seen.append((msg.partition, msg.offset, msg.value.decode()))
        print(f"{name}  p={msg.partition} off={msg.offset} {msg.value.decode()}")
        if len(seen) >= 6:
            break
    print(f"{name} assigned partitions this poll window: {sorted({p for p, _, _ in seen})}")
    consumer.close()


t1 = threading.Thread(target=run_worker, args=("worker-a",))
t2 = threading.Thread(target=run_worker, args=("worker-b",))
t1.start()
time.sleep(0.5)
t2.start()
t1.join()
t2.join()
print("Kill one worker in class: the group rebalances and the survivor takes more partitions.")
