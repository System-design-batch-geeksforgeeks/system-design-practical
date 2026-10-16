# Infra playbook — Flink (perspective 2)

Labs **01–04**. Developer (jobs as the client): [developer-guide.md](developer-guide.md).

```powershell
.\scripts\cluster-up.ps1
# UI http://localhost:8081
.\scripts\submit-job.ps1 -Job wordcount
.\scripts\list-jobs.ps1
docker stop flink-taskmanager-1
docker start flink-taskmanager-1
.\scripts\cancel-job.ps1 -JobId <id>
```

Checkpoints: `flink\data\checkpoints`. REST: `http://localhost:8081/jobs`.
