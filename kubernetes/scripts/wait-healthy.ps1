#Requires -Version 5.1
param([int]$TimeoutSec = 180)
$ErrorActionPreference = "Stop"
Write-Host "Waiting for deployment/web available..."
kubectl -n lecture wait --for=condition=available --timeout="${TimeoutSec}s" deploy/web
if ($LASTEXITCODE -ne 0) { exit 1 }
Write-Host "Ready."
