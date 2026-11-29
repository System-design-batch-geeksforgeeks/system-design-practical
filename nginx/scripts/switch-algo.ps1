#Requires -Version 5.1
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet("roundrobin", "weighted", "leastconn", "iphash", "hash", "random", "backup", "split", "stream")]
  [string]$Algo
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
$src = Join-Path $Root "config\algos\$Algo.conf"
if (-not (Test-Path $src)) { throw "missing $src" }
docker exec nginx-lb nginx -v 2>&1 | Out-String | ForEach-Object {
  if ($_ -match "openresty") {
    throw "OpenResty is up. Use OSS: .\scripts\cluster-up.ps1 then switch-algo."
  }
}
Copy-Item $src (Join-Path $Root "config\nginx.conf") -Force
docker exec nginx-lb nginx -t
if ($LASTEXITCODE -ne 0) {
  Copy-Item (Join-Path $Root "config\algos\roundrobin.conf") (Join-Path $Root "config\nginx.conf") -Force
  throw "nginx -t failed; restored roundrobin"
}
docker exec nginx-lb nginx -s reload
Write-Host "Reloaded: $Algo"
Write-Host "Hit: .\scripts\hit.ps1    Browser: http://localhost:18080/demo/"
if ($Algo -eq "stream") {
  Write-Host "L4 also on http://localhost:18090/"
}
