#Requires -Version 5.1
$ErrorActionPreference = "Continue"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
Write-Host "=== compose ==="
docker compose ps 2>$null
docker compose -f docker-compose.sharded.yml ps 2>$null
Write-Host ""
docker exec ch-01 clickhouse-client --query "SELECT 1" 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  Write-Host "=== system.clusters ==="
  docker exec ch-01 clickhouse-client -q "SELECT cluster, shard_num, replica_num, host_name FROM system.clusters WHERE cluster='lecture' ORDER BY shard_num, replica_num"
  Write-Host ""
  Write-Host "=== system.replicas ==="
  docker exec ch-01 clickhouse-client -q "SELECT database, table, replica_name, total_replicas, active_replicas, is_readonly FROM system.replicas WHERE database='lecture'"
}
Write-Host "HTTP ch-01 http://localhost:8123  ch-02 http://localhost:8124"
