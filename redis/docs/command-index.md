# Command index (copy-paste during class)

Run from the **`redis/` directory**. PowerShell: `Set-ExecutionPolicy -Scope Process Bypass` once per window.

## Lifecycle

```powershell
.\scripts\cluster-up.ps1
.\scripts\load-data.ps1
.\scripts\cluster-status.ps1
.\scripts\redis-cli.ps1
.\scripts\redis-cli.ps1 -Node 2
.\scripts\cluster-up-sentinel.ps1
.\scripts\cluster-up-cluster.ps1
.\scripts\cluster-down.ps1
.\scripts\reset-cluster.ps1
```

## Replication / persistence

```powershell
docker exec redis-1 redis-cli INFO replication
docker exec redis-1 redis-cli SET sensor:1 42
docker exec redis-2 redis-cli GET sensor:1
docker exec redis-1 redis-cli BGSAVE
docker exec redis-1 redis-cli INFO persistence
```

## Sentinel

```powershell
docker exec sentinel-1 redis-cli -p 26379 SENTINEL get-master-addr-by-name lecture-primary
docker stop redis-1
docker start redis-1
```

## Cluster

```powershell
docker exec redis-c1 redis-cli cluster nodes
docker exec redis-c1 redis-cli cluster keyslot user:alice
```

## Clients

```powershell
.\scripts\run-client.ps1 -Demo cache
.\scripts\run-client.ps1 -Demo pubsub
.\scripts\run-client.ps1 -Demo streams
.\scripts\run-client.ps1 -Demo cluster
.\scripts\run-client.ps1 -Demo commands
.\scripts\run-client.ps1 -Demo commands -Lang java
.\scripts\run-client.ps1 -Demo cache -Lang java
```
