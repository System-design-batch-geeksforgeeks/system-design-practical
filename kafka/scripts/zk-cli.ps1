#Requires -Version 5.1
$ErrorActionPreference = "Stop"
Write-Host "Interactive zkCli on zookeeper-1 (ZK mode only)."
docker exec -it zookeeper-1 zookeeper-shell zookeeper-1:2181
