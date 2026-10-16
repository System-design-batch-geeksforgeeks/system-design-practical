# Infra playbook — ClickHouse (perspective 2)

Labs **01–05**. Developer: [developer-guide.md](developer-guide.md).

```powershell
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
docker exec ch-01 clickhouse-client -q "SELECT * FROM system.clusters WHERE cluster='lecture'"
docker exec ch-01 clickhouse-client -q "SELECT * FROM system.replicas WHERE database='lecture'"
curl http://localhost:8123/ping
docker stop ch-02
docker start ch-02
.\scripts\cluster-up-sharded.ps1   # exclusive 2x2
```

Parts: `clickhouse\data\ch-01\store\`. Keepers: ports 9181–9183.
