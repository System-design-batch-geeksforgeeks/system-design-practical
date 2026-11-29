# 07 — Custom algorithm (OpenResty Lua)

**Goal:** Write the peer pick in Lua. OSS `nginx:alpine` **cannot** do `balancer_by_lua` — that is why this stack is exclusive.

Nginx OSS custom options in the real world:

| Approach | In this kit |
| --- | --- |
| `hash $variable` | Lab 04 (not a new algorithm) |
| OpenResty `balancer_by_lua_block` | **This lab** |
| Compile a C `ngx_http_upstream_*` module | Explain only (too slow for class) |
| NGINX Plus APIs / JS module extras | Not licensed here |

```powershell
.\scripts\cluster-up-openresty.ps1
.\scripts\run-client.ps1 -Demo custom
```

```bash
./scripts/cluster-up-openresty.sh
./scripts/run-client.sh custom
```

```powershell
curl.exe -s http://localhost:18080/
curl.exe -s -H "X-User-Id: 0" http://localhost:18080/
curl.exe -s -H "X-User-Id: 1" http://localhost:18080/
curl.exe -s -H "X-User-Id: 3" http://localhost:18080/
```

```bash
curl -s http://localhost:18080/; echo
curl -s -H "X-User-Id: 0" http://localhost:18080/; echo
curl -s -H "X-User-Id: 1" http://localhost:18080/; echo
curl -s -H "X-User-Id: 3" http://localhost:18080/; echo
```

Rule in `config/openresty.conf`: `(X-User-Id % 3) + 1` selects app-1..3. Missing header → app-1. User `0` and `3` are the same backend.

Open the Lua on the projector. That is the whole “custom algorithm” demo.
