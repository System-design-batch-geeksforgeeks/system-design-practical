#Requires -Version 5.1
$ErrorActionPreference = "Stop"
docker exec pg-coordinator pg_isready -U lecture -d lecture 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  docker exec -it pg-coordinator psql -U lecture -d lecture
  exit $LASTEXITCODE
}
docker exec -it pg-primary psql -U lecture -d lecture
