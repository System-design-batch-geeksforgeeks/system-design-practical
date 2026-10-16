#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

Write-Host "Stopping Redis containers (data on disk is kept under .\data)."
docker compose -f docker-compose.yml -f docker-compose.sentinel.yml down 2>$null
docker compose down 2>$null
docker compose -f docker-compose.cluster.yml down 2>$null
Write-Host "Stopped. To wipe AOF/RDB and start clean: .\scripts\reset-cluster.ps1"
