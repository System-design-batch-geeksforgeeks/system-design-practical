#Requires -Version 5.1
param(
  [int]$TimeoutSec = 120
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
. (Join-Path $PSScriptRoot "lib-kafka.ps1")

Write-Host "Waiting for Kafka bootstrap kafka-1:9092 (timeout ${TimeoutSec}s)..."
$deadline = (Get-Date).AddSeconds($TimeoutSec)
while ((Get-Date) -lt $deadline) {
  try {
    Invoke-KafkaTopics --list 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
      Write-Host "Brokers are accepting metadata requests."
      return
    }
  } catch {
    Write-Host "  not ready yet..."
  }
  Write-Host "  not ready yet..."
  Start-Sleep -Seconds 5
}
Write-Host "Timed out. Logs:"
docker logs kafka-1 --tail 40
exit 1
