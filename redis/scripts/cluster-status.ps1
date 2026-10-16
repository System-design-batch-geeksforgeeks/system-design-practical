#Requires -Version 5.1
$ErrorActionPreference = "Continue"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

Write-Host "=== docker compose ==="
docker compose ps 2>$null
docker compose -f docker-compose.cluster.yml ps 2>$null
Write-Host ""

docker exec redis-1 redis-cli ping 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  Write-Host "=== replication ==="
  docker exec redis-1 redis-cli INFO replication
  Write-Host ""
  Write-Host "=== persistence ==="
  docker exec redis-1 redis-cli INFO persistence
}

docker exec sentinel-1 redis-cli -p 26379 ping 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  Write-Host ""
  Write-Host "=== sentinel master ==="
  docker exec sentinel-1 redis-cli -p 26379 SENTINEL get-master-addr-by-name lecture-primary
}

docker exec redis-c1 redis-cli ping 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  Write-Host ""
  Write-Host "=== cluster nodes ==="
  docker exec redis-c1 redis-cli cluster nodes
}
