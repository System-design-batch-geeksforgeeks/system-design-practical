#Requires -Version 5.1
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet("fof", "upsert", "query")]
  [string]$Demo,
  [ValidateSet("python", "java")]
  [string]$Lang = "python"
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
if ($Lang -eq "java") {
  docker compose --profile java build lecture-java | Out-Host
  docker compose --profile java run --rm lecture-java lecture.dgraph.QueryWalkthrough
  exit $LASTEXITCODE
}
docker compose --profile client build lecture-client | Out-Host
switch ($Demo) {
  "fof" { docker compose --profile client run --rm lecture-client python friends_of_friends.py }
  "upsert" { docker compose --profile client run --rm lecture-client python upsert_email.py }
  "query" { docker compose --profile client run --rm lecture-client python query_walkthrough.py }
}
