#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

New-Item -ItemType Directory -Force -Path @(
  "data/node1", "data/node2", "data/node3"
) | Out-Null

Write-Host "Starting 3-node Cassandra lecture cluster..."
Write-Host "First boot usually takes 3-6 minutes. Nodes start one after another on purpose."
docker compose up -d
if ($LASTEXITCODE -ne 0) {
  throw "docker compose up failed. Is Docker Desktop running?"
}

& (Join-Path $PSScriptRoot "wait-healthy.ps1")
Write-Host ""
Write-Host "Cluster status:"
docker exec cassandra-1 nodetool status
Write-Host ""
Write-Host "Next: .\scripts\load-schema.ps1"
