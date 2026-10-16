#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

New-Item -ItemType Directory -Force -Path @(
  "data/redis-1", "data/redis-2", "data/redis-3"
) | Out-Null

Write-Host "Starting Redis primary + 2 replicas..."
docker compose up -d redis-1 redis-2 redis-3
if ($LASTEXITCODE -ne 0) {
  throw "docker compose up failed. Is Docker Desktop running?"
}

& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host ""
docker exec redis-1 redis-cli INFO replication
Write-Host ""
Write-Host "Next: .\scripts\load-data.ps1"
