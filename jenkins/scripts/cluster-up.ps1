#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
New-Item -ItemType Directory -Force -Path "data/jenkins_home" | Out-Null
Write-Host "Building Jenkins image (plugins) and starting controller..."
docker compose up -d --build
if ($LASTEXITCODE -ne 0) { throw "docker compose up failed." }
& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host ""
Write-Host "UI: http://localhost:8082   user=admin  password=lecture"
Write-Host "Next: .\scripts\trigger-build.ps1"
