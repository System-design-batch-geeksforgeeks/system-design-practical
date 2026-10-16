# Command index

From `kubernetes/`.

```powershell
.\scripts\cluster-up.ps1
.\scripts\cluster-status.ps1
.\scripts\apply-demo.ps1
.\scripts\wait-healthy.ps1
.\scripts\cluster-down.ps1
.\scripts\reset-cluster.ps1

kubectl get nodes -o wide
kubectl -n lecture get deploy,rs,pods,svc -o wide
kubectl -n lecture delete pod <name>
kubectl -n lecture set image deploy/web nginx=nginx:1.27
kubectl -n lecture rollout status deploy/web
kubectl -n lecture rollout restart deploy/web
kubectl -n lecture describe deploy web

.\scripts\run-client.ps1 -Demo pods
.\scripts\run-client.ps1 -Demo pods -Lang java
```

Browser: http://localhost:30080
