# 01 — Zero and two Alphas

**Goal:** Zero elects itself; both Alphas register.

```powershell
.\scripts\cluster-up.ps1
```

Ratel: http://localhost:8000 — set Dgraph server to `http://localhost:8080`.

Zero assigns **groups** and **tablets**. Alphas store data and serve queries. Students should not call Zero “the database.”

```powershell
.\scripts\cluster-status.ps1
```

`/state` is noisy JSON — zoom `groups` / `tablets` / `zeros` on the projector.
