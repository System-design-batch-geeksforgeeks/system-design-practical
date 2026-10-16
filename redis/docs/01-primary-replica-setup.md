# 01 — Bring up primary + two replicas

**Goal:** One writable primary, two replicas that answer `PONG` and show `role:slave`.

**Time:** 5 minutes (image pull extra on first boot).

## Why three containers still count

Each container has its own Redis process, AOF directory, and replication offset. The Windows host is only the hypervisor. Students should think of `redis-1` as the primary machine in a rack.

Redis replication is **not** Cassandra: there is a **primary**. Replicas are read copies (unless you later enable replica writes, which this kit does not).

## Start

From `redis/` in PowerShell:

```powershell
.\scripts\cluster-up.ps1
```

What this does:

1. Creates `.\data\redis-1`, `redis-2`, `redis-3`
2. Starts **redis-1** as primary (`appendonly yes`)
3. Starts **redis-2** and **redis-3** with `--replicaof redis-1 6379`

## Confirm

```powershell
.\scripts\cluster-status.ps1
```

You want `role:master` on redis-1 and `connected_slaves:2`.

```powershell
.\scripts\load-data.ps1
.\scripts\redis-cli.ps1
```

```text
SET lecture ping
GET lecture
```

On a replica (`.\scripts\redis-cli.ps1 -Node 2`):

```text
GET user:alice
SET should-fail 1
```

Replica writes should be rejected (`READONLY`).

## Troubleshooting

| Symptom | Fix |
| --- | --- |
| `Connection refused` | Wait; `.\scripts\wait-healthy.ps1` |
| `connected_slaves:0` | `docker logs redis-2 --tail 40`; DNS `redis-1` on the compose network |
| Port 6379 busy | Stop another local Redis |
