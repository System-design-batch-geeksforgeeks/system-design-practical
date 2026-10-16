#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

Write-Host "Redis Cluster cannot share the replica stack. Stopping other Redis compose projects..."
docker compose -f docker-compose.yml -f docker-compose.sentinel.yml down 2>$null
docker compose down 2>$null

1..6 | ForEach-Object {
  New-Item -ItemType Directory -Force -Path ("data/cluster/c{0}" -f $_) | Out-Null
}

Write-Host "Starting 6 Redis Cluster nodes (3 primaries + 3 replicas)..."
docker compose -f docker-compose.cluster.yml up -d redis-c1 redis-c2 redis-c3 redis-c4 redis-c5 redis-c6
if ($LASTEXITCODE -ne 0) {
  throw "docker compose up failed. Is Docker Desktop running?"
}

Write-Host "Waiting for nodes to accept connections..."
@("redis-c1", "redis-c2", "redis-c3", "redis-c4", "redis-c5", "redis-c6") | ForEach-Object {
  $node = $_
  for ($i = 0; $i -lt 30; $i++) {
    docker exec $node redis-cli ping 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) { break }
    Start-Sleep -Seconds 1
  }
}

$info = docker exec redis-c1 redis-cli cluster info 2>$null
if ($info -match "cluster_state:ok") {
  Write-Host "Cluster already formed."
} else {
  Write-Host "Forming cluster..."
  docker exec redis-c1 redis-cli --cluster create `
    redis-c1:6379 redis-c2:6379 redis-c3:6379 `
    redis-c4:6379 redis-c5:6379 redis-c6:6379 `
    --cluster-replicas 1 --cluster-yes
}

docker exec redis-c1 redis-cli cluster nodes
Write-Host ""
Write-Host "Next: .\scripts\run-client.ps1 -Demo cluster"
