#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

Write-Host "Loading seed/00-load.redis into redis-1 (primary)..."
Get-Content (Join-Path $Root "seed/00-load.redis") | docker exec -i redis-1 redis-cli
Write-Host "Verify on a replica (read):"
docker exec redis-2 redis-cli GET user:alice
Write-Host "Done."
