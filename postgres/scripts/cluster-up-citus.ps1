#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
Write-Host "Citus cannot share the streaming-replica stack (ports 15432-15434). Stopping it..."
docker compose --profile client --profile java down 2>$null
docker compose down 2>$null
New-Item -ItemType Directory -Force -Path @("data/citus-coordinator", "data/citus-worker-1", "data/citus-worker-2") | Out-Null
Write-Host "Starting Citus coordinator + 2 workers..."
docker compose -f docker-compose.citus.yml up -d pg-coordinator pg-worker-1 pg-worker-2
if ($LASTEXITCODE -ne 0) { throw "docker compose up failed." }
& (Join-Path $PSScriptRoot "wait-healthy.ps1") -TimeoutSec 180
Write-Host ""
& (Join-Path $PSScriptRoot "cluster-status.ps1")
Write-Host ""
Write-Host "Next: .\scripts\load-schema.ps1"
