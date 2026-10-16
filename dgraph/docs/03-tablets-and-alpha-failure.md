# 03 — Tablets and Alpha failure

**Goal:** See tablet assignment; kill alpha2; explain RF=1 honestly.

After schema load, `cluster-status` `/state` lists tablets on group 1 (often a single group with two Alphas — membership vs replica).

With `--replicas=1`, each tablet has **one** replica. Stopping an Alpha can make some predicates unavailable:

```powershell
docker stop dgraph-alpha2
```

Retry the Ratel query and the Python fof client. If everything still works, all tablets sat on alpha1 — say that out loud (small graphs often do). Then:

```powershell
docker stop dgraph-alpha1
```

Queries fail. Start them again. **This is why production uses 3 Alphas and `--replicas=3` (Raft groups).** We did not fake RF=3 with two containers.
