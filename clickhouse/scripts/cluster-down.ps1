#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
Write-Host "Stopping ClickHouse / Keeper (data kept under .\data)."
docker compose --profile client down 2>$null
docker compose down 2>$null
docker compose -f docker-compose.sharded.yml --profile client down 2>$null
docker compose -f docker-compose.sharded.yml down 2>$null
Write-Host "Stopped. Wipe: .\scripts\reset-cluster.ps1"
