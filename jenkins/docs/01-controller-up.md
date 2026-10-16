# 01 — Bring up the controller

```powershell
.\scripts\cluster-up.ps1
```

Open http://localhost:8082 — **admin** / **lecture**. You should land on a controller that already has job `lecture-pipeline` (Job DSL from JCasC). There is **no** “unlock Jenkins” password file demo; we turned the wizard off on purpose.

`data\jenkins_home` is the controller’s disk (jobs, build history).
