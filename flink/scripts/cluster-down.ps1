#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
docker compose down
Write-Host "Stopped. Wipe: .\scripts\reset-cluster.ps1"
