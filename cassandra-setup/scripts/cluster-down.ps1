#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

Write-Host "Stopping containers (data on disk is kept under .\data)."
docker compose -f docker-compose.yml -f docker-compose.multi-dc.yml down 2>$null
docker compose down
Write-Host "Stopped. To wipe SSTables and start clean: .\scripts\reset-cluster.ps1"
