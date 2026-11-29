#Requires -Version 5.1
$ErrorActionPreference = "Continue"
Write-Host "=== compose ==="
docker compose ps 2>$null
docker compose -f docker-compose.openresty.yml ps 2>$null
Write-Host ""
Write-Host "=== nginx -v ==="
docker exec nginx-lb nginx -v
Write-Host ""
Write-Host "=== upstream snippet ==="
docker exec nginx-lb nginx -T 2>$null | Select-String -Pattern "least_conn|ip_hash|hash |random|weight=|backup|balancer_by_lua|server app-" | Select-Object -First 40
Write-Host ""
Write-Host "=== sample hit ==="
try { Invoke-RestMethod http://localhost:18080/ | ConvertTo-Json -Compress } catch { Write-Host $_ }
Write-Host "Direct backends: :18081 :18082 :18083"
Write-Host "Demo UI: http://localhost:18080/demo/"
