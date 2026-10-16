#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

New-Item -ItemType Directory -Force -Path @("data/checkpoints", "jobs") | Out-Null
Write-Host "Starting Flink JobManager + 2 TaskManagers..."
docker compose up -d
if ($LASTEXITCODE -ne 0) { throw "docker compose up failed." }
& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host ""
& (Join-Path $PSScriptRoot "cluster-status.ps1")
Write-Host ""
Write-Host "UI: http://localhost:8081"
Write-Host "Next: .\scripts\submit-job.ps1 -Job wordcount"
