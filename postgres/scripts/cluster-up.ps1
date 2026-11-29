#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
New-Item -ItemType Directory -Force -Path @("data/pg-primary", "data/pg-replica-1", "data/pg-replica-2") | Out-Null
Write-Host "Citus stack is exclusive (same host ports). Stopping it if present..."
docker compose -f docker-compose.citus.yml --profile client --profile java down 2>$null
docker compose -f docker-compose.citus.yml down 2>$null
Write-Host "Starting Postgres primary + 2 hot standbys..."
docker compose up -d pg-primary pg-replica-1 pg-replica-2
if ($LASTEXITCODE -ne 0) { throw "docker compose up failed. Is Docker Desktop running?" }
& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host ""
& (Join-Path $PSScriptRoot "cluster-status.ps1")
Write-Host ""
Write-Host "Next: .\scripts\load-schema.ps1"
