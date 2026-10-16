#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
New-Item -ItemType Directory -Force -Path @("data/zero", "data/alpha1", "data/alpha2") | Out-Null
Write-Host "Starting Dgraph Zero + 2 Alphas + Ratel..."
docker compose up -d zero alpha1 alpha2 ratel
if ($LASTEXITCODE -ne 0) { throw "docker compose up failed." }
& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host ""
& (Join-Path $PSScriptRoot "cluster-status.ps1")
Write-Host "Ratel: http://localhost:8000  (connect to http://localhost:8080)"
Write-Host "Next: .\scripts\load-schema.ps1"
