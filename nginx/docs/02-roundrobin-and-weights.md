# 02 — Round-robin and weights

**Goal:** Change the algorithm by **editing config and reloading**, not by restarting backends.

```powershell
.\scripts\switch-algo.ps1 -Algo roundrobin
.\scripts\hit.ps1 -N 15
.\scripts\switch-algo.ps1 -Algo weighted
.\scripts\hit.ps1 -N 20
```

```bash
./scripts/switch-algo.sh roundrobin
./scripts/hit.sh 15
./scripts/switch-algo.sh weighted
./scripts/hit.sh 20
```

`weighted.conf` sets `app-1` `weight=3`. Expect roughly 60% app-1.

Open `config/algos/weighted.conf` on the projector. Diff vs roundrobin is **three numbers**.

`nginx -s reload` applies the file. Connections drain; you did not rebuild images.

## Internals teaser

Nginx does **smooth weighted round-robin** (`current_weight += effective_weight`, pick max, then subtract total). Not “three tickets then one ticket.” See [internals-in-depth.md](internals-in-depth.md).

`worker_processes 1` in this kit so one counter is visible. Production `auto` means **each worker has its own cursor** unless you reason in aggregates.
