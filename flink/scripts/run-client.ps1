#Requires -Version 5.1
param(
  [ValidateSet("rest")]
  [string]$Demo = "rest"
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
docker compose --profile client build lecture-client | Out-Host
docker compose --profile client run --rm lecture-client python rest_walkthrough.py
