#Requires -Version 5.1
$ErrorActionPreference = "Continue"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
Write-Host "=== compose ==="
docker compose ps 2>$null
docker compose -f docker-compose.citus.yml ps 2>$null
Write-Host ""
docker exec pg-coordinator pg_isready -U lecture -d lecture 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  Write-Host "=== citus_version ==="
  docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT citus_version();"
  Write-Host "=== workers ==="
  docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT * FROM citus_get_active_worker_nodes();"
  Write-Host "Host: localhost:15432 coordinator. Workers 15433/15434."
  exit 0
}
docker exec pg-primary pg_isready -U lecture -d lecture 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  Write-Host "=== pg_stat_replication ==="
  docker exec pg-primary psql -U lecture -d lecture -c "SELECT application_name, client_addr, state, sync_state, replay_lsn FROM pg_stat_replication;"
  Write-Host "=== pg_is_in_recovery ==="
  docker exec pg-primary psql -U lecture -d lecture -c "SELECT pg_is_in_recovery();"
  docker exec pg-replica-1 psql -U lecture -d lecture -c "SELECT pg_is_in_recovery();"
  docker exec pg-replica-2 psql -U lecture -d lecture -c "SELECT pg_is_in_recovery();"
  Write-Host "Host: localhost:15432 primary, 15433/15434 replicas."
  exit 0
}
Write-Host "No stack is up."
