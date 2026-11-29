# Infra playbook — Nginx (perspective 2)

Labs **01–07**. Developer HTTP: [developer-guide.md](developer-guide.md). Internals: [internals-in-depth.md](internals-in-depth.md).

```powershell
.\scripts\cluster-up.ps1
.\scripts\switch-algo.ps1 -Algo weighted
.\scripts\hit.ps1 -N 20
docker exec nginx-lb nginx -T
docker exec nginx-lb nginx -s reload
docker stop nginx-app-1
docker start nginx-app-1
docker logs nginx-lb --tail 30
```

```bash
./scripts/cluster-up.sh
./scripts/switch-algo.sh weighted
./scripts/hit.sh 20
docker exec nginx-lb nginx -T
docker exec nginx-lb nginx -s reload
docker stop nginx-app-1
docker start nginx-app-1
docker logs nginx-lb --tail 30
```

OpenResty:

```powershell
.\scripts\cluster-up-openresty.ps1
curl.exe -s -H "X-User-Id: 1" http://localhost:18080/
```

```bash
./scripts/cluster-up-openresty.sh
curl -s -H "X-User-Id: 1" http://localhost:18080/; echo
```

## Recover

| Symptom | Action |
| --- | --- |
| `nginx -t` fail after switch | `reset` copies roundrobin back; read the error |
| All 502 | backends down — `docker ps`; wait-healthy |
| ip_hash all one server | expected from one laptop |
| OpenResty + switch-algo | not supported; cluster-up OSS first |
| Port in use | leftover kit — `cluster-down` |
