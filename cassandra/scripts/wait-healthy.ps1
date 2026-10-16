#Requires -Version 5.1
param(
  [int]$ExpectedUn = 3,
  [int]$TimeoutSec = 420
)
$ErrorActionPreference = "Stop"

Write-Host "Waiting for $ExpectedUn node(s) in UN (Up/Normal) state (timeout ${TimeoutSec}s)..."
$deadline = (Get-Date).AddSeconds($TimeoutSec)

while ((Get-Date) -lt $deadline) {
  try {
    $status = docker exec cassandra-1 nodetool status 2>$null
    if ($LASTEXITCODE -eq 0 -and $status) {
      $un = ([regex]::Matches($status, '(?m)^UN\s+')).Count
      Write-Host ("  UN={0}/{1}" -f $un, $ExpectedUn)
      if ($un -ge $ExpectedUn) {
        Write-Host "Cluster is ready."
        return
      }
    }
  } catch {
    Write-Host "  cassandra-1 not ready yet..."
  }
  Start-Sleep -Seconds 8
}

Write-Host "Timed out. Last nodetool status:"
docker exec cassandra-1 nodetool status
exit 1
