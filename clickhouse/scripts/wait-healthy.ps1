#Requires -Version 5.1
param(
  [int]$Expected = 2,
  [int]$TimeoutSec = 120
)
$ErrorActionPreference = "Stop"
Write-Host "Waiting for $Expected ClickHouse replica(s) to answer SELECT 1 (timeout ${TimeoutSec}s)..."
$deadline = (Get-Date).AddSeconds($TimeoutSec)
$nodes = @("ch-01", "ch-02", "ch-03", "ch-04")
while ((Get-Date) -lt $deadline) {
  $ok = 0
  foreach ($n in $nodes) {
    docker exec $n clickhouse-client --query "SELECT 1" 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { $ok++ }
  }
  Write-Host ("  ready={0}/{1}" -f $ok, $Expected)
  if ($ok -ge $Expected) {
    Write-Host "ClickHouse is ready."
    return
  }
  Start-Sleep -Seconds 4
}
Write-Host "Timed out. docker logs ch-01 --tail 40"
exit 1
