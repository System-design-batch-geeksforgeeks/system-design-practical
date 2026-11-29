# 03 — least_conn

**Goal:** New requests go to the peer with the fewest **active** connections.

```powershell
.\scripts\switch-algo.ps1 -Algo leastconn
.\scripts\run-client.ps1 -Demo leastconn
```

```bash
./scripts/switch-algo.sh leastconn
./scripts/run-client.sh leastconn
```

The client holds two `/slow?ms=4000` requests, then fires fast `/`. The idle backend should take most fast hits.

Manual version (two terminals):

```powershell
# terminal A
curl.exe http://localhost:18080/slow?ms=8000
# terminal B  (same, second slow)
curl.exe http://localhost:18080/slow?ms=8000
# terminal C immediately
.\scripts\hit.ps1 -N 9
```

```bash
# terminal A
curl "http://localhost:18080/slow?ms=8000"
# terminal B
curl "http://localhost:18080/slow?ms=8000"
# terminal C immediately
./scripts/hit.sh 9
```

## What it is not

Not “least response time” (`least_time` is **NGINX Plus**). OSS tracks connection **count**, not latency.
