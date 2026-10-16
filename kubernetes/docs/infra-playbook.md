# Infra playbook — Kubernetes (perspective 2)

Labs **01–04**. Developer (`kubectl` + Python/Java wrappers): [developer-guide.md](developer-guide.md).

```powershell
.\scripts\cluster-up.ps1
kubectl get nodes -o wide
kubectl -n lecture get deploy,rs,pods,svc -o wide
kubectl -n lecture delete pod <name>
kubectl -n lecture rollout restart deploy/web
```

Browser http://localhost:30080. kind cluster name `lecture`.
