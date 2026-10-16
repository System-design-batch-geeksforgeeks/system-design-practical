#Requires -Version 5.1
param([int]$TimeoutSec = 120)
$ErrorActionPreference = "Stop"
Write-Host "Waiting for Alpha HTTP /health (timeout ${TimeoutSec}s)..."
$deadline = (Get-Date).AddSeconds($TimeoutSec)
while ((Get-Date) -lt $deadline) {
  docker run --rm --network lecture-dgraph curlimages/curl:8.5.0 curl -sf http://alpha1:8080/health 2>$null | Out-Null
  if ($LASTEXITCODE -eq 0) {
    Write-Host "Alpha1 is healthy."
    return
  }
  Write-Host "  not ready..."
  Start-Sleep -Seconds 4
}
Write-Host "Timed out. docker logs dgraph-alpha1 --tail 40"
exit 1
