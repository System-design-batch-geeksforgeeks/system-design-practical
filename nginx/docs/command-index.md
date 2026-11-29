# Command index

Run from **`nginx/`**. Every script has both `.ps1` (Windows PowerShell) and `.sh` (macOS / Linux / Git Bash).

## Lifecycle

```powershell
.\scripts\cluster-up.ps1
.\scripts\cluster-up-openresty.ps1
.\scripts\cluster-status.ps1
.\scripts\hit.ps1 -N 12
.\scripts\cluster-down.ps1
.\scripts\reset-cluster.ps1
```

```bash
chmod +x scripts/*.sh
./scripts/cluster-up.sh
./scripts/cluster-up-openresty.sh
./scripts/cluster-status.sh
./scripts/hit.sh 12
./scripts/cluster-down.sh
./scripts/reset-cluster.sh
```

## Algorithms (OSS)

```powershell
.\scripts\switch-algo.ps1 -Algo roundrobin
.\scripts\switch-algo.ps1 -Algo weighted
.\scripts\switch-algo.ps1 -Algo leastconn
.\scripts\switch-algo.ps1 -Algo iphash
.\scripts\switch-algo.ps1 -Algo hash
.\scripts\switch-algo.ps1 -Algo random
.\scripts\switch-algo.ps1 -Algo backup
.\scripts\switch-algo.ps1 -Algo split
.\scripts\switch-algo.ps1 -Algo stream
docker exec nginx-lb nginx -T
docker exec nginx-lb nginx -s reload
```

```bash
./scripts/switch-algo.sh roundrobin
./scripts/switch-algo.sh weighted
./scripts/switch-algo.sh leastconn
./scripts/switch-algo.sh iphash
./scripts/switch-algo.sh hash
./scripts/switch-algo.sh random
./scripts/switch-algo.sh backup
./scripts/switch-algo.sh split
./scripts/switch-algo.sh stream
docker exec nginx-lb nginx -T
docker exec nginx-lb nginx -s reload
```

## Fail a backend

```bash
docker stop nginx-app-1
docker start nginx-app-1
```

## Clients

```powershell
.\scripts\run-client.ps1 -Demo hit
.\scripts\run-client.ps1 -Demo hit -Lang java
.\scripts\run-client.ps1 -Demo hash
.\scripts\run-client.ps1 -Demo leastconn
.\scripts\run-client.ps1 -Demo custom
```

```bash
./scripts/run-client.sh hit
./scripts/run-client.sh hit java
./scripts/run-client.sh hash
./scripts/run-client.sh leastconn
./scripts/run-client.sh custom
```

Browser: http://localhost:18080/demo/
