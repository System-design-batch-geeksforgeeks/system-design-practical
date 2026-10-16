#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
Write-Host "Applying sql/00-schema.sql ON CLUSTER..."
Get-Content (Join-Path $Root "sql/00-schema.sql") -Raw | docker exec -i ch-01 clickhouse-client --multiquery
Write-Host "Loading sample rows on ch-01 (replicates to ch-02)..."
Get-Content (Join-Path $Root "sql/01-sample-data.sql") -Raw | docker exec -i ch-01 clickhouse-client --multiquery
Write-Host "Rows on ch-01 / ch-02:"
docker exec ch-01 clickhouse-client -q "SELECT hostName() AS h, count() FROM lecture.events_local"
docker exec ch-02 clickhouse-client -q "SELECT hostName() AS h, count() FROM lecture.events_local"
Write-Host "Next: .\scripts\clickhouse-client.ps1"
