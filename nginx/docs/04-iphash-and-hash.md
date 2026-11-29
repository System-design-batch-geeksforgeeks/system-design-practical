# 04 — Affinity: ip_hash vs hash $variable

**Goal:** Sticky vs application key. One laptop cannot demo ip_hash spread — say that.

## ip_hash

```powershell
.\scripts\switch-algo.ps1 -Algo iphash
.\scripts\hit.ps1 -N 12
```

```bash
./scripts/switch-algo.sh iphash
./scripts/hit.sh 12
```

All twelve should be the **same** backend (your host IP is one address). That is success, not a bug.

`ip_hash` hashes the client address (IPv4 /24 historically for some versions; modern nginx hashes the address Nginx sees). Everyone behind NAT looks like one client.

## hash $arg_user consistent (the teaching sticky)

```powershell
.\scripts\switch-algo.ps1 -Algo hash
.\scripts\run-client.ps1 -Demo hash
```

```bash
./scripts/switch-algo.sh hash
./scripts/run-client.sh hash
```

Or browser http://localhost:18080/demo/ — buttons **alice** vs **bob**.

`consistent` is Ketama-style: adding a server remaps **some** keys, not all. Without `consistent`, `hash` is modulo and a new peer reshuffles almost everything.

This is how far OSS goes toward “custom algorithm” **without Lua**: you choose the **key**, Nginx still uses its hash implementation.
