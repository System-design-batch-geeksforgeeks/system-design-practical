# Internals in depth — Flink

Streaming runtime, not a database. State + checkpoints are the durability story.

## 1. Job graph vs execution graph

`StreamExecutionEnvironment` / SQL compiles to a **JobGraph** (operators + data flows). The JobManager turns that into an **ExecutionGraph**: parallel **tasks** = operator × parallelism. Tasks are scheduled into **slots** on TaskManagers (`taskmanager.numberOfTaskSlots`). Slot sharing packs a chain of operators into one slot when possible.

JobManager: RPC, scheduler, checkpoint coordinator, REST. **Not** where keyed state lives.

## 2. Network buffers and backpressure

Records travel as **buffers** over Netty-like TCP between tasks. If a downstream task is slow, buffers fill → **backpressure** (UI color). Credit-based flow control: the receiver advertises credits. This kit can show backpressure if you crank datagen; often too quiet.

## 3. Checkpointing (Chandy–Lamport style)

Periodic **barriers** injected at sources. An operator checkpoints in-flight state when it has received the barrier on all inputs (alignment; unaligned checkpoints exist). State backends:

- **HashMapStateBackend** (this kit) — JVM objects, snapshot to `file://` checkpoint dir.
- RocksDBStateBackend — local RocksDB, incremental checkpoints (not enabled here).

Recovery: JM restores task state from the latest completed checkpoint, rewinds sources. **Exactly-once** vs **at-least-once** is a checkpoint + sink contract (`CHECKPOINTING_MODE`). Killing a TM is lab 03.

Barriers + **watermarks** are different events on the stream.

## 4. Keyed state and timers

`keyBy` partitions by key hash across parallel instances. ValueState/ListState/MapState are **per key** on that TM. Timers fire on processing time or event time (watermark). Restarting a TM without a checkpoint **loses** that heap state.

## 5. Watermarks

Event-time timestamp in the record. Watermark `W` means “expect no more events with ts < W” (heuristic). Late data after W hits side outputs or is dropped. Datagen watermarks in this kit are tidy; production watermarks are the hard part.

## 6. JM HA (what we do not run)

Without JM HA, killing the JobManager kills the job. Production uses ZooKeeper/K8s + HA metadata. Say it; don’t demo a 20-minute ZK stack here.

## 7. Shuffle and keyed partitioning

`keyBy` / SQL `GROUP BY` is a **network shuffle**: `hash(key) % parallelism` picks the target subtask. Two records with the same key always hit the same keyed-state instance. That is the Flink analogue of a Kafka partition — except the shuffle is inside the job, not a durable log (unless you add Kafka as source/sink; this kit does not).

## 8. Checkpoint files on this laptop

After a streaming job: `flink/data/checkpoints/` (bind-mounted). You should see job-id directories with `_metadata` plus operator-state files. That is the durable snapshot. HashMap backend writes the whole heap map; RocksDB would write incremental SST files (not enabled).
