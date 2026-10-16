#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
. (Join-Path $PSScriptRoot "lib-kafka.ps1")

if (Test-KafkaKraft) {
  docker compose -f docker-compose.kraft.yml --profile ui up -d kafka-ui
} else {
  docker compose -f docker-compose.zookeeper.yml --profile ui up -d kafka-ui
}
Write-Host "Kafka UI: http://localhost:8090"
