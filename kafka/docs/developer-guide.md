# Developer guide — Kafka (perspective 3)

You are writing an application. You bootstrap **brokers**, not ZooKeeper and not the KRaft quorum. The Java and Python APIs are the same ideas: **AdminClient** (topics, groups), **Producer** (append), **Consumer** (read + commit offsets).

Bootstrap **inside Docker clients in this kit:** `kafka-1:9092,kafka-2:9092,kafka-3:9092`  
**From the Windows/macOS host:** `localhost:19092,localhost:19093,localhost:19094`

Run after `cluster-up-*` and preferably `load-topics` (creates `lecture-events`).

## What the platform gives you

| Capability | API | What you get back |
| --- | --- | --- |
| Create / describe / delete topics | Admin | topic names, partition count, RF, configs |
| Publish a record | Producer `send` | `RecordMetadata`: topic, **partition**, **offset**, timestamp |
| Read a record | Consumer `poll` | `ConsumerRecord`: key, value, partition, offset, headers, timestamp |
| Share work | same `group.id` | assignment of partitions; lag is on the broker |
| Independent replay | different `group.id` | a second cursor on the same log |
| Durability knob | `acks=1` vs `all` | slower vs safer produce |
| Delivery cursor | commit offsets | not an ack-to-delete; the log remains |

There is **no** `queue.delete(messageId)`. Retention / compaction remove bytes, not your consumer.

## AdminClient surface (what operators hide behind `kafka-topics`)

| Method | You send | You get |
| --- | --- | --- |
| `createTopics` | name, partitions, RF, optional configs | `CreateTopicsResult` (futures per topic); errors: `TopicExistsException` |
| `describeTopics` | topic names | per-partition **leader**, **replicas**, **ISR**, topic id |
| `listTopics` | (internal flag) | names including `__consumer_offsets` if requested |
| `describeCluster` | — | cluster id, controller, nodes |
| `listConsumerGroups` / `describeConsumerGroups` | group ids | members, assignment, state (`Stable` / `PreparingRebalance`) |
| `listConsumerGroupOffsets` | group | `TopicPartition → OffsetAndMetadata` |
| `deleteTopics` | names | metadata delete (data gone after retention of delete marker) |

Python walkthrough: `client/admin_walkthrough.py`. Java: `lecture.kafka.AdminWalkthrough`.

## Walkthrough A — create a topic (Admin)

Python:

```powershell
.\scripts\run-client.ps1 -Demo admin
```

Java:

```powershell
.\scripts\run-client.ps1 -Demo admin -Lang java
```

You should see `lecture-dev` created (3 partitions, RF=3) and a describe dump: partition → leader → replicas. **Creating a topic is a metadata change** (controller). It is not a produce.

If the topic already exists, the walkthrough prints the existing description (idempotent enough for class).

## Walkthrough B — publish (Producer)

```powershell
.\scripts\run-client.ps1 -Demo producer
.\scripts\run-client.ps1 -Demo producer -Lang java
```

Each `send` is **asynchronous** until you `get()` / wait on the callback. The important return value is **`RecordMetadata`**:

- `partition()` — which log you landed on (keyed vs round-robin/sticky)
- `offset()` — index in that log (what a consumer will see)
- `timestamp()` — broker or create time

Same key (`user-alice`) must stick to one partition (Java and Python both print this). Headers in the Java demo (`source=java-walkthrough`) show up on `ConsumerRecord.headers()`.

`acks=all` in the walkthrough: the call returns after ISR has the record (see internals). Errors you will actually see: `TimeoutException`, `NotEnoughReplicasException`, `UnknownTopicOrPartitionException` (metadata not ready).

## Walkthrough C — subscribe and poll (Consumer)

```powershell
.\scripts\run-client.ps1 -Demo consumer
.\scripts\run-client.ps1 -Demo consumer -Lang java
```

Sequence the API forces on you:

1. `subscribe(topics)` — join group (or static assignment with `assign`, which **skips** group protocol)
2. `poll(Duration)` — fetch, heartbeat, handle rebalance. **No poll = dead member.**
3. Process records (your code).
4. Commit: auto (`enable.auto.commit`) or `commitSync` / `commitAsync`.

Printed fields: `topic-partition@offset key=... value=...`. That offset is how you seek (`seek(TopicPartition, offset)`) to replay.

Two processes, **same** `group.id` → competing consumers. Two **different** groups → both see the same messages (pub/sub of logs, not a queue).

**`subscribe` vs `assign`:** `subscribe` joins the group protocol (rebalance, committed offsets). `assign(List<TopicPartition>)` is a manual cursor — **no** group, **you** own seek/commit. Use subscribe in services; assign in tools and tests.

`poll` return type is `ConsumerRecords`: iterable of `ConsumerRecord`. Empty poll is normal (timeout). Never block inside `poll` longer than `max.poll.interval.ms` without calling `poll` again — the member is kicked out.

## Walkthrough D — keys, groups, acks, commits (already in the kit)

```powershell
.\scripts\run-client.ps1 -Demo keyed
.\scripts\run-client.ps1 -Demo group
.\scripts\run-client.ps1 -Demo acks
.\scripts\run-client.ps1 -Demo commit
```

| Demo | Developer takeaway |
| --- | --- |
| keyed | partitioner(key) is your sharding; null key ≠ sticky user |
| group | scale-out by adding members, not by adding topics |
| acks | latency vs durability; API identical on ZK and KRaft |
| commit | crash without commit → at-least-once redelivery |

Java keyed produce:

```powershell
.\scripts\run-client.ps1 -Demo keyed -Lang java
```

## Minimal Java shape (what you copy into a real service)

```java
Properties p = new Properties();
p.put(ProducerConfig.BOOTSTRAP_SERVERS_CONFIG, "kafka-1:9092,kafka-2:9092,kafka-3:9092");
p.put(ProducerConfig.KEY_SERIALIZER_CLASS_CONFIG, StringSerializer.class);
p.put(ProducerConfig.VALUE_SERIALIZER_CLASS_CONFIG, StringSerializer.class);
p.put(ProducerConfig.ACKS_CONFIG, "all");
KafkaProducer<String, String> producer = new KafkaProducer<>(p);
RecordMetadata md = producer.send(new ProducerRecord<>("lecture-events", "user-alice", "hello")).get();
// md.partition(), md.offset()
producer.close();
```

Consumer: `GROUP_ID_CONFIG`, `AUTO_OFFSET_RESET_CONFIG=earliest`, `subscribe`, loop `poll`.

## Minimal Python shape

```python
from kafka import KafkaProducer, KafkaConsumer, KafkaAdminClient
from kafka.admin import NewTopic
admin = KafkaAdminClient(bootstrap_servers=BOOTSTRAP)
# admin.create_topics([NewTopic("lecture-dev", 3, 3)])
producer = KafkaProducer(bootstrap_servers=BOOTSTRAP, acks="all")
fut = producer.send("lecture-events", key=b"user-alice", value=b"hello")
print(fut.get().partition, fut.get().offset)
```

## Configs developers actually touch

| Config | Typical | Why |
| --- | --- | --- |
| `bootstrap.servers` | 3 brokers | metadata + failover |
| `acks` | `all` for money | ISR |
| `enable.idempotence` | true (Java) | retries without dupes |
| `linger.ms` / `batch.size` | 5–20 ms / 16–64 KB | throughput |
| `group.id` | stable per service | assignment |
| `auto.offset.reset` | `earliest` vs `latest` | empty group start |
| `max.poll.interval.ms` | ≥ processing time | slow processor = rebalance |
| `isolation.level` | `read_committed` if EOS | skip aborted txns |

## ZK vs KRaft from the app

**Zero code change.** If someone “switches the cluster to KRaft,” you keep the same `bootstrap.servers` list (this kit even keeps the same host ports). Internals of metadata storage are perspective 1.

## Source files

| Language | Files |
| --- | --- |
| Python | `client/admin_walkthrough.py`, `producer_walkthrough.py`, `consumer_walkthrough.py`, plus keyed/group/acks/commit |
| Java | `client/java/src/main/java/lecture/kafka/*.java` |
