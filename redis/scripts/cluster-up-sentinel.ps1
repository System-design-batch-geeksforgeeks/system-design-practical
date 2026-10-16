#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

New-Item -ItemType Directory -Force -Path @(
  "data/redis-1", "data/redis-2", "data/redis-3"
) | Out-Null

Write-Host "Starting Redis primary + replicas + 3 Sentinels..."
docker compose -f docker-compose.yml -f docker-compose.sentinel.yml up -d
if ($LASTEXITCODE -ne 0) {
  throw "docker compose up failed. Is Docker Desktop running?"
}

& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host "Waiting for Sentinel quorum..."
for ($i = 0; $i -lt 10; $i++) {
  docker exec sentinel-1 redis-cli -p 26379 SENTINEL master lecture-primary 2>$null | Out-Null
  if ($LASTEXITCODE -eq 0) {
    Write-Host "Sentinels are watching lecture-primary."
    docker exec sentinel-1 redis-cli -p 26379 SENTINEL get-master-addr-by-name lecture-primary
    Write-Host "Next: stop redis-1 to watch failover (see docs/03-sentinel-failover.md)"
    exit 0
  }
  Start-Sleep -Seconds 2
}
Write-Host "Sentinel not ready yet. Check: docker logs sentinel-1"
exit 1
