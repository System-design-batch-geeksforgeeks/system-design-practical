#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
kubectl apply -f manifests/
Write-Host "Applied manifests/ in namespace lecture."
