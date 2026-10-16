#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
& (Join-Path $PSScriptRoot "check-prereqs.ps1")
Write-Host "Creating kind cluster 'lecture' (1 control-plane + 2 workers)..."
$existing = kind get clusters 2>$null
if ($existing -match "(?m)^lecture$") {
  Write-Host "Cluster already exists."
} else {
  kind create cluster --config kind-config.yaml --wait 180s
  if ($LASTEXITCODE -ne 0) { throw "kind create failed" }
}
& (Join-Path $PSScriptRoot "apply-demo.ps1")
& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host ""
& (Join-Path $PSScriptRoot "cluster-status.ps1")
Write-Host "App: http://localhost:30080"
