#Requires -Version 5.1
param([int]$TimeoutSec = 90)
$ErrorActionPreference = "Stop"
Write-Host "Waiting for Flink REST on jobmanager:8081 (timeout ${TimeoutSec}s)..."
$deadline = (Get-Date).AddSeconds($TimeoutSec)
while ((Get-Date) -lt $deadline) {
  docker exec flink-jobmanager bash -c "exec 3<>/dev/tcp/127.0.0.1/8081" 2>$null
  if ($LASTEXITCODE -eq 0) {
    Write-Host "JobManager REST is up."
    return
  }
  Write-Host "  not ready..."
  Start-Sleep -Seconds 3
}
Write-Host "Timed out. docker logs flink-jobmanager --tail 40"
exit 1
