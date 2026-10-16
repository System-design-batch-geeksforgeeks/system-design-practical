# Flink lecture kit

Parent index: [../README.md](../README.md). Run commands from **this `flink/` directory**.

One JobManager and two TaskManagers on Docker. The “client” is a **job** (JAR or SQL), not a CRUD driver. Kafka is **not** wired in — sources are datagen / bundled examples so this kit stands alone.

## Three perspectives

1. **Internals** — job/execution graph, barriers, keyed state, watermarks: [docs/internals-in-depth.md](docs/internals-in-depth.md)
2. **Infra** — JM/TMs, submit, kill TM: labs 01–04 and [docs/infra-playbook.md](docs/infra-playbook.md)
3. **Developer** — SQL + DataStream Java + REST: [docs/developer-guide.md](docs/developer-guide.md)

## What you can prove live vs what you only explain

| Topic | Live evidence | Honest limit |
| --- | --- | --- |
| JM vs TM | UI overview, 2 TMs × 2 slots | One laptop |
| Parallelism | Job graph, `parallelism.default: 2` | Tiny CPU |
| Checkpoints | `data/checkpoints` after a streaming job | HashMap state backend |
| TM failure | `docker stop flink-taskmanager-1`, job restarts | Not a lost rack |
| Watermarks | SQL `WATERMARK FOR event_ts` | Datagen, not messy event time |
| Backpressure | UI metrics if you raise datagen rate | Easy to miss on a quiet job |

## Hardware

Docker **~3–4 GB**. UI: http://localhost:8081

## Quick start

```powershell
cd flink
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\cluster-up.ps1
.\scripts\submit-job.ps1 -Job wordcount
```

```bash
chmod +x scripts/*.sh
./scripts/cluster-up.sh
./scripts/submit-job.sh wordcount
```

Streaming SQL (attached): `.\scripts\submit-job.ps1 -Job windows`

## Lecture path

1. [docs/00-windows-prerequisites.md](docs/00-windows-prerequisites.md)
2. [docs/01-jobmanager-taskmanagers.md](docs/01-jobmanager-taskmanagers.md)
3. [docs/02-jobs-parallelism.md](docs/02-jobs-parallelism.md)
4. [docs/03-checkpoints-and-tm-failure.md](docs/03-checkpoints-and-tm-failure.md)
5. [docs/04-watermarks-sql.md](docs/04-watermarks-sql.md)
6. [docs/developer-guide.md](docs/developer-guide.md)
7. [docs/internals-in-depth.md](docs/internals-in-depth.md)
8. [docs/infra-playbook.md](docs/infra-playbook.md)
9. [docs/05-lecture-runbook.md](docs/05-lecture-runbook.md)
10. [docs/architecture-cheat-sheet.md](docs/architecture-cheat-sheet.md)
11. [docs/command-index.md](docs/command-index.md)

## Teaching correction

**JobManager orchestrates. Keyed state lives on TaskManagers.** Killing the JM without HA loses the job (this kit has no JM HA — say so). Checkpoints are not Kafka offsets.

## Ports

| Port | What |
| --- | --- |
| 8081 | JobManager web UI / REST |

## Repo map

```
docker-compose.yml    JM + TM-1 + TM-2
jobs/                 SQL (datagen windows, watermarks)
client/               REST walkthrough
client/java/          DataStream WordCountJob
scripts/              up/down/submit/list/cancel
data/checkpoints/     bind mount
```
