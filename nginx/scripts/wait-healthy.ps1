#Requires -Version 5.1
param([int]$TimeoutSec = 90)
$ErrorActionPreference = "Continue"
Write-Host "Waiting for Nginx + 3 backends (timeout ${TimeoutSec}s)..."
$deadline = (Get-Date).AddSeconds($TimeoutSec)
while ((Get-Date) -lt $deadline) {
  $ok = 0
  foreach ($n in @("nginx-app-1", "nginx-app-2", "nginx-app-3")) {
    docker exec $n python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:8080/health')" 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { $ok++ }
  }
  docker exec nginx-lb wget -qO- http://127.0.0.1/nginx-health 2>$null | Out-Null
  $lb = 0
  if ($LASTEXITCODE -eq 0) { $lb = 1 }
  Write-Host "  backends=$ok/3 nginx=$lb"
  if ($ok -ge 3 -and $lb -eq 1) { Write-Host "Nginx lecture stack is ready."; exit 0 }
  Start-Sleep -Seconds 2
}
Write-Host "Timed out. docker logs nginx-lb --tail 40"
exit 1
