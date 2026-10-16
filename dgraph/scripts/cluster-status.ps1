#Requires -Version 5.1
$ErrorActionPreference = "Continue"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
Write-Host "=== compose ==="
docker compose ps
Write-Host ""
Write-Host "=== zero /state ==="
docker run --rm --network lecture-dgraph curlimages/curl:8.5.0 curl -sf http://zero:6080/state
Write-Host ""
Write-Host "Ratel http://localhost:8000  Alpha http://localhost:8080"
