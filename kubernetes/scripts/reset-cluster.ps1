#Requires -Version 5.1
$ErrorActionPreference = "Stop"
& (Join-Path $PSScriptRoot "cluster-down.ps1")
Write-Host "Recreate with .\scripts\cluster-up.ps1"
