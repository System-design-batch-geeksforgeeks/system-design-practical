#Requires -Version 5.1
param(
  [int]$Expected = 3,
  [int]$TimeoutSec = 90
)
$ErrorActionPreference = "Stop"

Write-Host "Waiting for $Expected Redis node(s) to PONG (timeout ${TimeoutSec}s)..."
$deadline = (Get-Date).AddSeconds($TimeoutSec)
$nodes = @("redis-1", "redis-2", "redis-3")

while ((Get-Date) -lt $deadline) {
  $ok = 0
  foreach ($n in $nodes) {
    $pong = docker exec $n redis-cli ping 2>$null
    if ($LASTEXITCODE -eq 0 -and "$pong" -match "PONG") { $ok++ }
  }
  Write-Host ("  PONG={0}/{1}" -f $ok, $Expected)
  if ($ok -ge $Expected) {
    Write-Host "Replica stack is ready."
    return
  }
  Start-Sleep -Seconds 3
}

Write-Host "Timed out."
docker compose ps
exit 1
