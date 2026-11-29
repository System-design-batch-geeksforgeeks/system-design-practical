#Requires -Version 5.1
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet("sql", "replica", "citus")]
  [string]$Demo,
  [ValidateSet("python", "java")]
  [string]$Lang = "python"
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
$composeArgs = @()
docker exec pg-coordinator pg_isready -U lecture -d lecture 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  $composeArgs = @("-f", "docker-compose.citus.yml")
} else {
  docker exec pg-primary pg_isready -U lecture -d lecture 2>$null | Out-Null
  if ($LASTEXITCODE -ne 0) { throw "No stack is up." }
}
if ($Lang -eq "java") {
  if ($Demo -ne "sql") { throw "java demos: sql" }
  docker compose @composeArgs --profile java build lecture-java | Out-Host
  docker compose @composeArgs --profile java run --rm lecture-java lecture.postgres.SqlWalkthrough
  exit $LASTEXITCODE
}
docker compose @composeArgs --profile client build lecture-client | Out-Host
switch ($Demo) {
  "sql" { docker compose @composeArgs --profile client run --rm lecture-client python sql_walkthrough.py }
  "replica" { docker compose @composeArgs --profile client run --rm lecture-client python replica_read.py }
  "citus" { docker compose @composeArgs --profile client run --rm lecture-client python citus_walkthrough.py }
}
