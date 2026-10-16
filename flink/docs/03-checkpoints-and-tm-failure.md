# 03 — Checkpoints and TaskManager failure

**Goal:** Checkpoint files on disk; killing a TM does not lose the streaming job.

Start a streaming SQL job (`windows`) and leave it running. Compose sets `execution.checkpointing.interval: 10s` and `state.checkpoints.dir: file:///flink-data/checkpoints`.

On the host:

```text
flink\data\checkpoints
```

After ~20 seconds you should see job-id folders. That is Flink’s recovery snapshot, **not** Kafka.

```powershell
docker stop flink-taskmanager-1
```

UI: TM count drops; the job goes to **RESTARTING** then **RUNNING** on the remaining TM (and later on TM-1 if you start it). Slots may be tight (2 remaining). Start it again:

```powershell
docker start flink-taskmanager-1
```

**Honest limit:** JobManager HA is off. `docker stop flink-jobmanager` kills the cluster’s brain — do that only as a “this is why we run JM HA in prod” aside, then `cluster-up` again.
