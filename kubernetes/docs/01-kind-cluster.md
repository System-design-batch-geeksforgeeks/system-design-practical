# 01 — kind cluster

**Goal:** Three Docker containers that `kubectl` treats as one API server + two workers.

```powershell
.\scripts\cluster-up.ps1
```

```powershell
kind get nodes --name lecture
kubectl get nodes -o wide
docker ps --format "{{.Names}}"
```

You should see `lecture-control-plane`, `lecture-worker`, `lecture-worker2` (names vary slightly by kind version). The host is not a kubelet.

http://localhost:30080 should show **kind lecture app**.
