#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

Write-Host "Stopping cluster and deleting .\data (all SSTables, commitlogs, hints)."
docker compose -f docker-compose.yml -f docker-compose.multi-dc.yml down 2>$null
docker compose down
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue (Join-Path $Root "data")
Write-Host "Wiped. Start again with: .\scripts\cluster-up.ps1"
