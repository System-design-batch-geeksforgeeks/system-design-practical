#Requires -Version 5.1
Write-Host "=== docker compose ==="
docker compose ps
Write-Host ""
Write-Host "=== nodetool status ==="
docker exec cassandra-1 nodetool status
Write-Host ""
Write-Host "=== schema agreement ==="
docker exec cassandra-1 nodetool describecluster
