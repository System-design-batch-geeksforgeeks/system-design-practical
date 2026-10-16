# 02 — Submit a job and see parallelism

**Goal:** WordCount appears in the UI; SQL job uses parallelism 2.

```powershell
.\scripts\submit-job.ps1 -Job wordcount
.\scripts\list-jobs.ps1
```

WordCount in the image is a **bounded** example — it may finish quickly. That is useful: finished jobs stay under `flink list -a`. Open the job in the UI and show the graph.

Streaming (print sink in the terminal):

```powershell
.\scripts\submit-job.ps1 -Job windows
```

`jobs/datagen-windows.sql` sets `parallelism.default = 2`. In the UI, operators should show parallelism 2 across the two TMs (slot sharing may pack chains).

Cancel:

```powershell
.\scripts\list-jobs.ps1
.\scripts\cancel-job.ps1 -JobId <id>
```
