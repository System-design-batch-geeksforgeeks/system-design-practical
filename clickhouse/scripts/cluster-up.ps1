#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

New-Item -ItemType Directory -Force -Path @(
  "data/keeper-1", "data/keeper-2", "data/keeper-3", "data/ch-01", "data/ch-02"
) | Out-Null

Write-Host "Starting ClickHouse Keeper (3) + 1 shard x 2 replicas..."
docker compose up -d keeper-1 keeper-2 keeper-3
if ($LASTEXITCODE -ne 0) { throw "docker compose up failed. Is Docker Desktop running?" }
Start-Sleep -Seconds 3
docker compose up -d ch-01 ch-02
if ($LASTEXITCODE -ne 0) { throw "docker compose up failed." }

& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host ""
& (Join-Path $PSScriptRoot "cluster-status.ps1")
Write-Host ""
Write-Host "Next: .\scripts\load-schema.ps1"
