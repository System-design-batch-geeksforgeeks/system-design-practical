#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
Write-Host "Custom Lua balancer cannot share the OSS Nginx container (same ports). Stopping it..."
docker compose --profile client --profile java down 2>$null
docker compose down 2>$null
Write-Host "Starting OpenResty + 3 backends (balancer_by_lua X-User-Id % 3)..."
docker compose -f docker-compose.openresty.yml up -d --build app-1 app-2 app-3 nginx
if ($LASTEXITCODE -ne 0) { throw "docker compose up failed." }
& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host ""
& (Join-Path $PSScriptRoot "cluster-status.ps1")
Write-Host ""
Write-Host "Try: curl.exe -s -H 'X-User-Id: 1' http://localhost:18080/"
Write-Host "Client: .\scripts\run-client.ps1 -Demo custom"
