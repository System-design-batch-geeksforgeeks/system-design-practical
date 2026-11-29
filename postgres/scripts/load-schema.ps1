#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
docker exec pg-coordinator pg_isready -U lecture -d lecture 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  Write-Host "Registering Citus workers + distributed/reference tables..."
  Get-Content (Join-Path $Root "sql\02-citus.sql") -Raw | docker exec -i pg-coordinator psql -U lecture -d lecture -v ON_ERROR_STOP=1
  docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT * FROM citus_get_active_worker_nodes();"
  docker exec pg-coordinator psql -U lecture -d lecture -c "SELECT count(*) AS events FROM events;"
  Write-Host "Next: .\scripts\psql.ps1"
  exit 0
}
docker exec pg-primary pg_isready -U lecture -d lecture 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  Write-Host "Applying schema on primary (replicas replay WAL)..."
  Get-Content (Join-Path $Root "sql\00-schema.sql") -Raw | docker exec -i pg-primary psql -U lecture -d lecture -v ON_ERROR_STOP=1
  Get-Content (Join-Path $Root "sql\01-sample-data.sql") -Raw | docker exec -i pg-primary psql -U lecture -d lecture -v ON_ERROR_STOP=1
  docker exec pg-primary psql -U lecture -d lecture -c "SELECT count(*) FROM events;"
  docker exec pg-replica-1 psql -U lecture -d lecture -c "SELECT count(*) FROM events;"
  Write-Host "Next: .\scripts\psql.ps1"
  exit 0
}
throw "No stack is up. .\scripts\cluster-up.ps1 or .\scripts\cluster-up-citus.ps1"
