# Infra playbook — Dgraph (perspective 2)

Labs **01–03**. Developer: [developer-guide.md](developer-guide.md).

```powershell
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
.\scripts\cluster-status.ps1
# Ratel http://localhost:8000 → Alpha http://localhost:8080
docker stop dgraph-alpha2
docker start dgraph-alpha2
```

Data: `dgraph\data\alpha1`, `zero`.
