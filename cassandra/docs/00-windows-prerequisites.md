# 00 — Windows prerequisites

Do this **once** on the lecture laptop the day before class. The cluster will not start if Docker has only the default 2 GB of RAM.

## 1. Install Docker Desktop

1. Install [Docker Desktop for Windows](https://docs.docker.com/desktop/setup/install/windows-install/).
2. During setup, enable **WSL 2** (required). Hyper-V-only mode is harder to support.
3. Reboot if Windows asks.
4. Start Docker Desktop and wait until the whale icon is idle (not “starting”).

Verify in PowerShell:

```powershell
docker version
docker compose version
```

You need Engine 24+ and Compose v2 (`docker compose`, not the old `docker-compose` python app).

## 2. Give Docker enough memory

Docker Desktop → **Settings** → **Resources**:

| Setting | Set to |
| --- | --- |
| Memory | **6 GB** minimum, **8 GB** if you will run the 5-node multi-DC lab |
| CPUs | 4 |
| Swap | 1 GB is fine |

Apply & restart.

If WSL2 backend is used, memory is often controlled by `%UserProfile%\.wslconfig`:

```ini
[wsl2]
memory=8GB
processors=4
```

Restart WSL after editing: `wsl --shutdown`, then start Docker Desktop again.

## 3. Disk and antivirus

- Free **10 GB** on the drive that holds this kit (`cassandra/` plus Docker volumes).
- Windows Defender real-time scanning of `.\data\` can make flushes look slow. For the lecture, add an exclusion on the repo folder, or accept that the first flush is sluggish.

## 4. Ports that must be free

On the host, these must not already be in use:

```powershell
netstat -ano | findstr "9042 9043 9044"
```

If something else (local Cassandra, another Docker compose) owns 9042, stop it.

## 5. Pull the image the night before

Classroom Wi-Fi will fail you.

```powershell
docker pull cassandra:5.0
docker pull python:3.12-slim
```

## 6. Allow PowerShell scripts in the lecture window

Windows may refuse `.\scripts\cluster-up.ps1`. In **that** PowerShell window only:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

Do not change the machine-wide execution policy.

## 7. Optional: Windows Terminal + two panes

You will live in 2–3 terminals:

1. **Control** — `nodetool`, compose, scripts  
2. **cqlsh** — queries and `TRACING ON`  
3. **Logs** — `.\scripts\watch-gossip.ps1`

## 8. You do **not** need

- A Linux VM per node  
- Java installed on Windows (it runs inside the containers)  
- `ccm` (Cassandra Cluster Manager) — Compose replaces it here  
- Opening firewall ports 7000/7199 on Windows — nodes talk on the Docker bridge

## 9. Smoke test Docker

```powershell
docker run --rm hello-world
```

If this fails, fix Docker Desktop before starting this kit.

## Common first-day failures

| Symptom | Cause | Fix |
| --- | --- | --- |
| `The system cannot find the file specified` / engine not running | Docker Desktop not started | Start it and wait |
| Nodes stay `UJ` / never `UN` | Not enough RAM; OOM killer | Raise Docker memory, `.\scripts\reset-cluster.ps1` |
| Two separate 1-node “clusters” | Started node 2 before node 1 was healthy | This compose file already sequences startup; do not `docker compose up` with a modified file that starts all at once **and** wipe `.\data` if you already split |
| `cqlsh: Connection refused` for 2 minutes | Normal first bootstrap | Wait; `.\scripts\wait-healthy.ps1` |
| `WSL 2 is not installed` | Windows feature missing | Docker Desktop installer can enable it; reboot |

When this page is done, go to [01-cluster-setup.md](01-cluster-setup.md).
