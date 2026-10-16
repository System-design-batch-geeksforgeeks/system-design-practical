#Requires -Version 5.1
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet("token", "coordinator", "coordinator-rr", "lwt", "crud")]
  [string]$Demo,
  [ValidateSet("python", "java")]
  [string]$Lang = "python"
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

if ($Lang -eq "java") {
  $cls = switch ($Demo) {
    "crud" { "lecture.cassandra.CrudWalkthrough" }
    "token" { "lecture.cassandra.TokenWalkthrough" }
    default { throw "java demos: crud, token" }
  }
  docker compose --profile java build lecture-java | Out-Host
  docker compose --profile java run --rm lecture-java $cls
  exit $LASTEXITCODE
}

docker compose --profile client build lecture-client | Out-Host
switch ($Demo) {
  "token" { docker compose --profile client run --rm lecture-client python token_aware_demo.py }
  "coordinator" { docker compose --profile client run --rm lecture-client python coordinator_demo.py }
  "coordinator-rr" { docker compose --profile client run --rm lecture-client python coordinator_demo.py --round-robin }
  "lwt" { docker compose --profile client run --rm lecture-client python lwt_race.py }
  "crud" { docker compose --profile client run --rm lecture-client python crud_walkthrough.py }
}
