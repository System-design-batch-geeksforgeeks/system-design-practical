# 04 — SQL watermarks (client = the job)

**Goal:** Event-time window with an explicit watermark.

```powershell
.\scripts\submit-job.ps1 -Job watermarks
```

[`jobs/watermarks.sql`](../jobs/watermarks.sql) declares `WATERMARK FOR event_ts AS event_ts - INTERVAL '2' SECOND` and a 5-second tumble. Datagen timestamps are in-order-ish; we are proving the **syntax and job graph**, not late-data hell.

Say: processing time (`PROCTIME` in the windows job) is wall clock on the TM. Event time is in the record. Watermarks tell Flink how late it should wait.

This kit does **not** read the Kafka lecture cluster. Optional homework: a Flink Kafka connector job later — not v1.
