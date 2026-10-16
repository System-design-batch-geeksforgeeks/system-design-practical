#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
. (Join-Path $PSScriptRoot "lib-kafka.ps1")

Stop-OtherKafka
New-Item -ItemType Directory -Force -Path @(
  "data/zk/zk-1", "data/zk/zk-2", "data/zk/zk-3",
  "data/zk/kafka-1", "data/zk/kafka-2", "data/zk/kafka-3"
) | Out-Null

Write-Host "Starting 3 ZooKeeper + 3 Kafka brokers (classic)..."
docker compose -f docker-compose.zookeeper.yml up -d
if ($LASTEXITCODE -ne 0) {
  throw "docker compose up failed. Is Docker Desktop running?"
}

& (Join-Path $PSScriptRoot "wait-healthy.ps1") -TimeoutSec 180
Write-Host ""
& (Join-Path $PSScriptRoot "cluster-status.ps1")
Write-Host ""
Write-Host "Next: .\scripts\load-topics.ps1"
