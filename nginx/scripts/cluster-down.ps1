#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
docker compose --profile client --profile java down 2>$null
docker compose down 2>$null
docker compose -f docker-compose.openresty.yml --profile client --profile java down 2>$null
docker compose -f docker-compose.openresty.yml down 2>$null
Write-Host "Stopped. Wipe: .\scripts\reset-cluster.ps1"
