# Kafka architecture cheat sheet

```text
Data plane (both modes)
  Producer --> partition leader --> replicas (ISR)
  Consumer group: one partition -> one consumer in that group

ZooKeeper mode
  App --> brokers --> ZooKeeper (/brokers/ids, /controller)

KRaft mode
  App --> brokers that are also voters
  Metadata log + Raft among controllers
```

```mermaid
flowchart TB
  prod[Producer]
  cons[ConsumerGroup]
  prod --> b1[kafka-1]
  prod --> b2[kafka-2]
  cons --> b1
  cons --> b3[kafka-3]
  subgraph zkMode [ZooKeeper mode]
    b1 --> zk[ZK ensemble]
    b2 --> zk
    b3 --> zk
  end
```
