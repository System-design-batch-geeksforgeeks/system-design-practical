# Infra playbook — Jenkins (perspective 2)

Labs **01–04**. Developer (Jenkinsfile + HTTP): [developer-guide.md](developer-guide.md).

```powershell
.\scripts\cluster-up.ps1
.\scripts\trigger-build.ps1
.\scripts\trigger-build.ps1 -FailFlaky
.\scripts\build-status.ps1
```

UI http://localhost:8082 admin/lecture. Disk: `jenkins\data\jenkins_home\jobs\lecture-pipeline\builds`.
