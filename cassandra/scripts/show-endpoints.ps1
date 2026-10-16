#Requires -Version 5.1
param(
  [string]$Keyspace = "lecture",
  [string]$Table = "users",
  [string]$PartitionKey = "alice"
)
Write-Host "Replicas that own $Keyspace.$Table partition '$PartitionKey':"
docker exec cassandra-1 nodetool getendpoints $Keyspace $Table $PartitionKey
Write-Host ""
Write-Host "Full ring tokens:"
docker exec cassandra-1 nodetool ring
