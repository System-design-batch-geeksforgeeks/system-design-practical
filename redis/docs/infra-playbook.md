# Infra playbook — Redis (perspective 2)

Labs **01–04** are the live ops track. Developers: [developer-guide.md](developer-guide.md).

```powershell
.\scripts\cluster-up.ps1
.\scripts\load-data.ps1
docker exec redis-1 redis-cli INFO replication
docker exec redis-1 redis-cli OBJECT ENCODING user:alice
docker exec redis-1 redis-cli BGSAVE
.\scripts\cluster-up-sentinel.ps1
docker stop redis-1
docker exec sentinel-1 redis-cli -p 26379 SENTINEL get-master-addr-by-name lecture-primary
.\scripts\reset-cluster.ps1
.\scripts\cluster-up-cluster.ps1
docker exec redis-c1 redis-cli cluster nodes
```

Files: `redis\data\redis-1\` (AOF/RDB). Cluster compose is exclusive of the replica stack.
