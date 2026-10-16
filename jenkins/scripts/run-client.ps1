#Requires -Version 5.1
param(
  [ValidateSet("api")]
  [string]$Demo = "api",
  [ValidateSet("python", "java")]
  [string]$Lang = "python"
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
if ($Lang -eq "java") {
  docker compose --profile java build lecture-java | Out-Host
  docker compose --profile java run --rm lecture-java
  exit $LASTEXITCODE
}
docker compose --profile client build lecture-client | Out-Host
docker compose --profile client run --rm lecture-client python api_walkthrough.py
