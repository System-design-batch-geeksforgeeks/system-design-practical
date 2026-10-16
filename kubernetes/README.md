# Kubernetes lecture kit (kind)

Parent index: [../README.md](../README.md). Run commands from **this `kubernetes/` directory**.

This is **not** Docker Compose of kubelet. **kind** runs a 1 control-plane + 2 worker cluster as Docker containers. `kubectl apply` is the client API (desired state). curl http://localhost:30080 is the end-user client.

## Three perspectives

1. **Internals** — apiserver/etcd, reconcile loops, kubelet, Services: [docs/internals-in-depth.md](docs/internals-in-depth.md)
2. **Infra** — kind, apply, delete pod, rollout: labs 01–04 and [docs/infra-playbook.md](docs/infra-playbook.md)
3. **Developer** — YAML + kubectl (Python/Java wrappers on the host): [docs/developer-guide.md](docs/developer-guide.md)

## What you can prove live vs what you only explain

| Topic | Live evidence | Honest limit |
| --- | --- | --- |
| Nodes | `kind get nodes`, `kubectl get nodes` | Docker, not three machines |
| Scheduler | 3 pods on workers | Tiny cluster |
| Self-heal | `kubectl delete pod` → new pod | ReplicaSet, not magic |
| Rolling update | `kubectl set image` / apply | One image tag bump |
| Service identity | ClusterIP vs NodePort 30080 | No cloud LB |
| ConfigMap vs Secret | HTML vs env token | Secret is still on disk in kind |
| Events | `kubectl describe` | |

## Hardware

Docker **4–6 GB**. kind + 3 nodes is heavier than Redis.

## Prerequisites beyond Docker

**kind** and **kubectl** on PATH — [docs/00-windows-prerequisites.md](docs/00-windows-prerequisites.md).

## Quick start

```powershell
cd kubernetes
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\cluster-up.ps1
```

```bash
chmod +x scripts/*.sh
./scripts/cluster-up.sh
```

Browser: http://localhost:30080

## Lecture path

1. [docs/00-windows-prerequisites.md](docs/00-windows-prerequisites.md)
2. [docs/01-kind-cluster.md](docs/01-kind-cluster.md)
3. [docs/02-pods-and-scheduler.md](docs/02-pods-and-scheduler.md)
4. [docs/03-self-heal-and-rolling-update.md](docs/03-self-heal-and-rolling-update.md)
5. [docs/04-services-config-secret.md](docs/04-services-config-secret.md)
6. [docs/developer-guide.md](docs/developer-guide.md)
7. [docs/internals-in-depth.md](docs/internals-in-depth.md)
8. [docs/infra-playbook.md](docs/infra-playbook.md)
9. [docs/05-lecture-runbook.md](docs/05-lecture-runbook.md)
10. [docs/architecture-cheat-sheet.md](docs/architecture-cheat-sheet.md)
11. [docs/command-index.md](docs/command-index.md)

## Teaching correction

**Desired state / reconciliation, not SSH.** Pods are ephemeral. The Service name is the stable identity. kind is not multi-AZ production.

## Ports

| Port | What |
| --- | --- |
| 30080 | NodePort mapped from the kind control-plane container |

## Repo map

```
kind-config.yaml     1 CP + 2 workers, port 30080
manifests/           namespace, ConfigMap, Secret, Deployment, Service
scripts/             kind create/delete + kubectl apply + host run-client
client/              list_pods.py (kubectl)
client/java/         ListPods.java (ProcessBuilder kubectl)
```
