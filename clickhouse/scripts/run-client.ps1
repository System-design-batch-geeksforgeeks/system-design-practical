#Requires -Version 5.1
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet("batch", "aggregate", "replica", "sql")]
  [string]$Demo,
  [ValidateSet("python", "java")]
  [string]$Lang = "python"
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

if ($Lang -eq "java") {
  if ($Demo -ne "sql") { throw "java demos: sql" }
  docker compose --profile java build lecture-java | Out-Host
  docker compose --profile java run --rm lecture-java lecture.clickhouse.SqlWalkthrough
  exit $LASTEXITCODE
}

$composeArgs = @()
docker exec ch-03 clickhouse-client --query "SELECT 1" 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  $composeArgs = @("-f", "docker-compose.sharded.yml")
}
docker compose @composeArgs --profile client build lecture-client | Out-Host
switch ($Demo) {
  "batch" { docker compose @composeArgs --profile client run --rm lecture-client python batch_insert.py }
  "aggregate" { docker compose @composeArgs --profile client run --rm lecture-client python aggregate.py }
  "replica" { docker compose @composeArgs --profile client run --rm lecture-client python replica_read.py }
  "sql" { docker compose @composeArgs --profile client run --rm lecture-client python sql_walkthrough.py }
}
