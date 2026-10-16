# 00 — Windows prerequisites

kind talks to **Docker Desktop**. Install **kubectl** and **kind** as well.

## 1. Docker

Same WSL2 Docker Desktop as the other kits. Give Docker **≥ 6 GB** if you also have leftover containers — `cluster-down` other kits first.

## 2. kubectl + kind

PowerShell (winget):

```powershell
winget install Kubernetes.kubectl
winget install Kubernetes.kind
```

Or Chocolatey: `choco install kubernetes-cli kind`.

GitHub: [kubectl](https://kubernetes.io/docs/tasks/tools/), [kind](https://kind.sigs.k8s.io/docs/user/quick-start/).

**Open a new terminal** so PATH updates. Verify:

```powershell
kubectl version --client
kind version
docker info
```

## 3. Ports

```powershell
netstat -ano | findstr "30080"
```

## 4. Pull the night before

```powershell
docker pull nginx:1.27-alpine
kind create cluster --name warmup
kind delete cluster --name warmup
```

The warmup pull downloads kind node images (large). Do not do this on classroom Wi-Fi.
