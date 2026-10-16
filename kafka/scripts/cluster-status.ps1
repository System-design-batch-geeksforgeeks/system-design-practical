#Requires -Version 5.1
$ErrorActionPreference = "Continue"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
. (Join-Path $PSScriptRoot "lib-kafka.ps1")

Write-Host "=== containers ==="
docker ps --format "table {{.Names}}`t{{.Status}}`t{{.Ports}}"
Write-Host ""
Invoke-KafkaTopics --list 2>$null
if ($LASTEXITCODE -eq 0) {
  Write-Host "=== lecture-events ==="
  Invoke-KafkaTopics --describe --topic lecture-events
}

if (Test-KafkaKraft) {
  Write-Host ""
  Write-Host "=== KRaft metadata quorum ==="
  docker exec kafka-1 /opt/kafka/bin/kafka-metadata-quorum.sh --bootstrap-server kafka-1:9092 describe --status
} else {
  docker exec zookeeper-1 echo 2>$null | Out-Null
  if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "=== ZooKeeper /brokers/ids ==="
    docker exec zookeeper-1 zookeeper-shell zookeeper-1:2181 ls /brokers/ids
    Write-Host "=== ZooKeeper /controller ==="
    docker exec zookeeper-1 zookeeper-shell zookeeper-1:2181 get /controller
  }
}
