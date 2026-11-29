#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
& (Join-Path $PSScriptRoot "cluster-down.ps1")
Copy-Item (Join-Path $Root "config\algos\roundrobin.conf") (Join-Path $Root "config\nginx.conf") -Force
Write-Host "Stopped and restored roundrobin.conf. Start with .\scripts\cluster-up.ps1"
