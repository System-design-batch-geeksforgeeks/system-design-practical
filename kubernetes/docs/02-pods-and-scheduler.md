# 02 — Pods and the scheduler

```powershell
kubectl -n lecture get pods -o wide
```

Three `web-*` pods, `NODE` column should include **workers**, not only the control-plane (kind may still schedule on the control-plane unless we taint — we did not taint, so CP can also take a pod). Point at `NODE` anyway: the scheduler picked a node.

```powershell
kubectl -n lecture get rs
kubectl -n lecture describe deploy web
```

Deployment owns ReplicaSet owns Pods. Students edit **replicas** in YAML, not `docker run`.
