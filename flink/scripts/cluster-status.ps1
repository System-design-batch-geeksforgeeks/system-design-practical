#Requires -Version 5.1
$ErrorActionPreference = "Continue"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
Write-Host "=== compose ==="
docker compose ps
Write-Host ""
Write-Host "=== jobs ==="
docker exec flink-jobmanager flink list -a
Write-Host "UI: http://localhost:8081"
