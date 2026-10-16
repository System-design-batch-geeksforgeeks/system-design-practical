# Infra playbook — Cassandra (perspective 2)

Operator track: labs **01–07** plus [08](08-application-vs-infra.md). Internals: [internals-in-depth.md](internals-in-depth.md). Developers: [developer-guide.md](developer-guide.md).

```powershell
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
.\scripts\cluster-status.ps1
docker exec cassandra-1 nodetool status
docker exec cassandra-1 nodetool ring
docker exec cassandra-1 nodetool getendpoints lecture users alice
docker exec cassandra-1 nodetool gossipinfo
docker stop cassandra-3          # DN; QUORUM still works
docker start cassandra-3
.\scripts\cqlsh.ps1              # TRACING ON
```

Data on disk: `cassandra\data\node1\data\lecture\`. Flush/compact: `nodetool flush` / `compact`. Multi-DC: `cluster-up-multidc`.
