# 04 — JCasC as desired state

Open `controller/casc.yaml`. Users, executors, job DSL live there. Editing a job only in the UI is the anti-pattern.

After you change CasC, rebuild/restart:

```powershell
.\scripts\cluster-down.ps1
.\scripts\cluster-up.ps1
```

Build history survives in `data\jenkins_home` unless you `reset-cluster`.

**docker.sock** is out of scope. A “Jenkins builds Docker images” lab needs DinD or a separate agent — both fight Docker Desktop on Windows. We do not do that in v1.
