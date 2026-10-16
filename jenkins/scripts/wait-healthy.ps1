#Requires -Version 5.1
param([int]$TimeoutSec = 180)
$ErrorActionPreference = "Stop"
Write-Host "Waiting for Jenkins UI and seeded job (timeout ${TimeoutSec}s)..."
$deadline = (Get-Date).AddSeconds($TimeoutSec)
while ((Get-Date) -lt $deadline) {
  try {
    Invoke-WebRequest -UseBasicParsing -Uri "http://localhost:8082/login" -TimeoutSec 5 | Out-Null
    $pair = "admin:lecture"
    $bytes = [Text.Encoding]::ASCII.GetBytes($pair)
    $auth = [Convert]::ToBase64String($bytes)
    Invoke-WebRequest -UseBasicParsing -Uri "http://localhost:8082/job/lecture-pipeline/api/json" -Headers @{ Authorization = "Basic $auth" } -TimeoutSec 5 | Out-Null
    Write-Host "Jenkins is ready. Job lecture-pipeline exists."
    return
  } catch {
    Write-Host "  not ready (first boot installs plugins)..."
  }
  Start-Sleep -Seconds 5
}
Write-Host "Timed out. docker logs jenkins --tail 50"
exit 1
