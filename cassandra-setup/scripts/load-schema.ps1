#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

Write-Host "Loading lecture keyspace and tables..."
cmd.exe /c "docker exec -i cassandra-1 cqlsh < `"$Root\cql\00-init.cql`""
if ($LASTEXITCODE -ne 0) { throw "Failed to load 00-init.cql" }

Write-Host "Loading sample users..."
cmd.exe /c "docker exec -i cassandra-1 cqlsh < `"$Root\cql\01-sample-data.cql`""
if ($LASTEXITCODE -ne 0) { throw "Failed to load 01-sample-data.cql" }

Write-Host "Schema loaded. Open cqlsh with: .\scripts\cqlsh.ps1"
