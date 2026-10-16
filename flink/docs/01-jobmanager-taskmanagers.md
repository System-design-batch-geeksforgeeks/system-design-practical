# 01 — JobManager + two TaskManagers

**Goal:** UI shows 1 JM, 2 TMs, 4 task slots (2 each).

```powershell
.\scripts\cluster-up.ps1
```

Open http://localhost:8081 — **Overview** should list two TaskManagers. **Task Managers** tab shows slots 2/2.

```powershell
docker exec flink-jobmanager flink list
```

Empty job list is fine. Students should not call the JobManager “the master of the data.” It is RPC + REST + scheduling. Operators run on TMs.
