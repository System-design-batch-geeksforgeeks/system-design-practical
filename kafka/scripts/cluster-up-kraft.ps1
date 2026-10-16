#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
. (Join-Path $PSScriptRoot "lib-kafka.ps1")

Stop-OtherKafka
New-Item -ItemType Directory -Force -Path @(
  "data/kraft/kafka-1", "data/kraft/kafka-2", "data/kraft/kafka-3"
) | Out-Null

Write-Host "Starting 3-broker KRaft cluster (no ZooKeeper)..."
docker compose -f docker-compose.kraft.yml up -d kafka-1 kafka-2 kafka-3
if ($LASTEXITCODE -ne 0) {
  throw "docker compose up failed. Is Docker Desktop running?"
}

& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host ""
& (Join-Path $PSScriptRoot "cluster-status.ps1")
Write-Host ""
Write-Host "Next: .\scripts\load-topics.ps1"
