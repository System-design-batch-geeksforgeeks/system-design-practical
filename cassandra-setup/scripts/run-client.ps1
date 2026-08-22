#Requires -Version 5.1
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet("token", "coordinator", "coordinator-rr", "lwt")]
  [string]$Demo
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

docker compose --profile client build lecture-client | Out-Host

switch ($Demo) {
  "token" { docker compose --profile client run --rm lecture-client python token_aware_demo.py }
  "coordinator" { docker compose --profile client run --rm lecture-client python coordinator_demo.py }
  "coordinator-rr" { docker compose --profile client run --rm lecture-client python coordinator_demo.py --round-robin }
  "lwt" { docker compose --profile client run --rm lecture-client python lwt_race.py }
}
