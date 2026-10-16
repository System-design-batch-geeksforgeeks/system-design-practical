"""acks=1 vs acks=all. 'all' waits for ISR; safer, slower. API is the same on ZK and KRaft."""
from kafka import KafkaProducer

BOOTSTRAP = ["kafka-1:9092", "kafka-2:9092", "kafka-3:9092"]
TOPIC = "lecture-events"


def produce(acks, label: str) -> None:
    producer = KafkaProducer(
        bootstrap_servers=BOOTSTRAP,
        value_serializer=lambda v: v.encode(),
        acks=acks,
        retries=3,
        request_timeout_ms=15000,
    )
    meta = producer.send(TOPIC, value=f"acks-{label}").get(timeout=20)
    print(f"acks={label!s:4} -> partition={meta.partition} offset={meta.offset}")
    producer.close()


produce(1, "1")
produce("all", "all")
print("Stop a broker and repeat: acks=all can block/fail if min.insync.replicas is not met.")
print("The producer code does not change between ZooKeeper mode and KRaft.")
