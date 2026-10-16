#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

Write-Host "Sharded stack is exclusive (same ports as the 1-shard compose). Stopping the other stack..."
docker compose --profile client down 2>$null
docker compose down 2>$null

New-Item -ItemType Directory -Force -Path @(
  "data/keeper-1", "data/keeper-2", "data/keeper-3",
  "data/ch-01", "data/ch-02", "data/ch-03", "data/ch-04"
) | Out-Null

Write-Host "Starting 2 shards x 2 replicas + Keeper..."
docker compose -f docker-compose.sharded.yml up -d
if ($LASTEXITCODE -ne 0) { throw "docker compose up failed." }

& (Join-Path $PSScriptRoot "wait-healthy.ps1") -Expected 4 -TimeoutSec 180
Write-Host ""
& (Join-Path $PSScriptRoot "cluster-status.ps1")
Write-Host ""
Write-Host "Re-run .\scripts\load-schema.ps1 so ON CLUSTER DDL reaches shard 2."
