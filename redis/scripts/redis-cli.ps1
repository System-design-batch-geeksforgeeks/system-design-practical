#Requires -Version 5.1
param(
  [int]$Node = 1
)
$ErrorActionPreference = "Stop"
docker exec -it "redis-$Node" redis-cli
