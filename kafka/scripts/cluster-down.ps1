#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

Write-Host "Stopping Kafka / ZooKeeper containers (data kept under .\data)."
docker compose -f docker-compose.kraft.yml --profile ui --profile client --profile java down 2>$null
docker compose -f docker-compose.zookeeper.yml --profile ui --profile client --profile java down 2>$null
Write-Host "Stopped. To wipe logs: .\scripts\reset-cluster.ps1"
