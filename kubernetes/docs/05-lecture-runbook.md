# 05 — Lecture runbook

kind node image must already be on the machine.

## Track A — 90 minutes

| Min | What | Doc |
| --- | --- | --- |
| 0–20 | kind nodes vs kubectl nodes, browser 30080 | 01 |
| 20–40 | Pods, RS, scheduler | 02 |
| 40–70 | delete pod, rolling update | 03 |
| 70–90 | Service / CM / Secret | 04 |

## Day-before

- [ ] kind + kubectl on PATH
- [ ] warmup kind cluster created and deleted (image pull)
- [ ] `cluster-up` once, browser works

## Live-demo rules

1. Never `kind delete` in the last 10 minutes (recreate is slow).
2. If NodePort fails, `kubectl -n lecture get svc,pods` and `docker ps` for the control-plane mapping.
3. Other kits’ Compose networks do not need to be down, but RAM does.

## Break-glass

| Failure | Recovery |
| --- | --- |
| `kind: command not found` | New terminal after winget; lab 00 |
| Image pull backoff | Campus Ethernet; `crictl` inside node is overkill — delete cluster, pull nginx on host, `kind load docker-image nginx:1.27-alpine --name lecture` |
| 30080 empty | Wait for ready; extraPortMappings only on CP |
