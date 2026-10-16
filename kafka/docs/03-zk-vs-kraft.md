# 03 — ZooKeeper vs KRaft (compare sheet)

Same **data plane**. Different **control plane**.

| | ZooKeeper mode | KRaft mode |
| --- | --- | --- |
| Who stores broker membership | ZK `/brokers/ids` | Kafka metadata log |
| Who is controller | A broker, claimed via ZK `/controller` | A voter in the KRaft quorum |
| Extra processes | 3 × ZooKeeper | None |
| Client bootstrap | `kafka-1:9092,...` | **the same** |
| Topic create / produce / consume | Same APIs | Same APIs |
| Image in this kit | `cp-zookeeper` + `cp-kafka` | `apache/kafka` |

## Demo sequence if you have 30 extra minutes

1. KRaft up → produce with `run-client keyed` → note partitions.
2. `reset-cluster` → ZooKeeper up → **same** `run-client keyed`.
3. Say: “We did not change Python.”

Do not try to run both compose files. Ports 19092–19094 collide by design.
