# Developer guide — Flink (perspective 3)

The “client” is a **job**: DataStream Java API, Table/SQL, or PyFlink. You submit to the JobManager; you do not `GET /rows`.

## What you get

| You do | Runtime does |
| --- | --- |
| `env.fromSource` / datagen SQL | sources emit records |
| `keyBy` / `GROUP BY` | shuffle by key hash |
| `window` + watermark | fire aggregations on event time |
| `execute` / `INSERT INTO` | JobGraph → tasks on TMs |
| REST `/jobs` | job id, vertices, checkpoints |

## Walkthroughs

SQL (already in kit):

```powershell
.\scripts\submit-job.ps1 -Job windows
.\scripts\submit-job.ps1 -Job watermarks
```

Java DataStream (builds a fat jar, `flink run`):

```powershell
.\scripts\submit-job.ps1 -Job java
```

Python REST listing (no PyFlink install required):

```powershell
.\scripts\run-client.ps1 -Demo rest
```

## Minimal DataStream Java

```java
StreamExecutionEnvironment env = StreamExecutionEnvironment.getExecutionEnvironment();
env.enableCheckpointing(10_000);
env.fromElements("a", "b", "a")
  .map(s -> Tuple2.of(s, 1)).returns(Types.TUPLE(Types.STRING, Types.INT))
  .keyBy(t -> t.f0)
  .sum(1)
  .print();
env.execute("lecture-sum");
```

SQL equivalent: `jobs/datagen-windows.sql`.

## Pitfalls

- Forgetting watermarks → event-time windows never fire.
- `parallelism` > slots → job waits or fails.
- Print sink is for class, not production (use Kafka/JDBC sinks later).
