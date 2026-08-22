#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

New-Item -ItemType Directory -Force -Path @(
  "data/node1", "data/node2", "data/node3", "data/node4", "data/node5"
) | Out-Null

Write-Host "Starting 5-node cluster (dc1=3, dc2=2). Extra RAM needed: ~5 GB for Cassandra heaps."
docker compose -f docker-compose.yml -f docker-compose.multi-dc.yml up -d
if ($LASTEXITCODE -ne 0) {
  throw "docker compose up failed."
}

& (Join-Path $PSScriptRoot "wait-healthy.ps1") -ExpectedUn 5
Write-Host ""
docker exec cassandra-1 nodetool status
Write-Host ""
Write-Host "Load NTS keyspace with: docker exec -i cassandra-1 cqlsh < cql/02-nts-keyspace.cql"
