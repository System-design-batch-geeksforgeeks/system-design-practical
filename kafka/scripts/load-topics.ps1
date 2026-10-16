#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
. (Join-Path $PSScriptRoot "lib-kafka.ps1")

Write-Host "Creating topic lecture-events (6 partitions, RF=3) if missing..."
$topics = Invoke-KafkaTopics --list
if ($topics -match "(?m)^lecture-events$") {
  Write-Host "already exists"
} else {
  Invoke-KafkaTopics --create --topic lecture-events --partitions 6 --replication-factor 3
}
Invoke-KafkaTopics --describe --topic lecture-events
Write-Host "Next: .\scripts\run-client.ps1 -Demo keyed"
