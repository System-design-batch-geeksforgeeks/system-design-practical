#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
Write-Host "OpenResty stack is exclusive (same host ports). Stopping it if present..."
docker compose -f docker-compose.openresty.yml --profile client --profile java down 2>$null
docker compose -f docker-compose.openresty.yml down 2>$null
Copy-Item (Join-Path $Root "config\algos\roundrobin.conf") (Join-Path $Root "config\nginx.conf") -Force
Write-Host "Starting Nginx OSS + 3 backends (round_robin)..."
docker compose up -d --build app-1 app-2 app-3 nginx
if ($LASTEXITCODE -ne 0) { throw "docker compose up failed. Is Docker Desktop running?" }
& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host ""
& (Join-Path $PSScriptRoot "cluster-status.ps1")
Write-Host ""
Write-Host "Browser: http://localhost:18080/demo/"
Write-Host "Switch algorithm: .\scripts\switch-algo.ps1 -Algo weighted"
