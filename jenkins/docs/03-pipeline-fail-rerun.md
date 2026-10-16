# 03 — Pipeline: fail, then rerun (the client)

The application contract is [`Jenkinsfile`](../Jenkinsfile). The live job is seeded from the same script inside [`controller/casc.yaml`](../controller/casc.yaml).

Success:

```powershell
.\scripts\trigger-build.ps1
Start-Sleep -Seconds 8
.\scripts\build-status.ps1
```

UI: job → last build → **Console** and **Stage View**. Artifact `artifact.txt` download.

Failure:

```powershell
.\scripts\trigger-build.ps1 -FailFlaky
```

Stage **Flaky** is red. Rerun without the switch — green. That is “fix the pipeline / params,” not “reboot Jenkins.”
