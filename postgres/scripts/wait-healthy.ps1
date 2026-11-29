#Requires -Version 5.1
param([int]$TimeoutSec = 120)
$ErrorActionPreference = "Stop"
Write-Host "Waiting for Postgres (timeout ${TimeoutSec}s)..."
$deadline = (Get-Date).AddSeconds($TimeoutSec)
while ((Get-Date) -lt $deadline) {
  docker exec pg-coordinator pg_isready -U lecture -d lecture 2>$null | Out-Null
  if ($LASTEXITCODE -eq 0) {
    $w = 0
    docker exec pg-worker-1 pg_isready -U lecture -d lecture 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { $w++ }
    docker exec pg-worker-2 pg_isready -U lecture -d lecture 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { $w++ }
    Write-Host "  citus coordinator up, workers ready=$w/2"
    if ($w -ge 2) { Write-Host "Citus is ready."; exit 0 }
  } else {
    docker exec pg-primary pg_isready -U lecture -d lecture 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
      $r = 0
      docker exec pg-replica-1 pg_isready -U lecture -d lecture 2>$null | Out-Null
      if ($LASTEXITCODE -eq 0) { $r++ }
      docker exec pg-replica-2 pg_isready -U lecture -d lecture 2>$null | Out-Null
      if ($LASTEXITCODE -eq 0) { $r++ }
      Write-Host "  primary up, replicas ready=$r/2"
      if ($r -ge 2) { Write-Host "Streaming replica stack is ready."; exit 0 }
    } else {
      Write-Host "  no postgres yet"
    }
  }
  Start-Sleep -Seconds 3
}
Write-Host "Timed out. docker logs pg-primary --tail 40"
exit 1
