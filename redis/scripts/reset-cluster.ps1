#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

& (Join-Path $PSScriptRoot "cluster-down.ps1")
Remove-Item -Recurse -Force -ErrorAction SilentlyContinue (Join-Path $Root "data")
Write-Host "Wiped. Start again with: .\scripts\cluster-up.ps1"
