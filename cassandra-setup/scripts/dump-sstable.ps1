#Requires -Version 5.1
param(
  [Parameter(Mandatory = $true)]
  [string]$Keyspace,
  [Parameter(Mandatory = $true)]
  [string]$Table,
  [ValidateSet("1", "2", "3", "4", "5")]
  [string]$Node = "1"
)

Write-Host "SSTable files on cassandra-$Node for $Keyspace.$Table :"
docker exec "cassandra-$Node" sh -c "ls -lah /var/lib/cassandra/data/${Keyspace}/${Table}-*/*Data.db 2>/dev/null || echo '(no Data.db yet — still in memtable, run: nodetool flush)'"

$first = docker exec "cassandra-$Node" sh -c "ls /var/lib/cassandra/data/${Keyspace}/${Table}-*/*Data.db 2>/dev/null | head -n 1"
if (-not $first) { exit 0 }

Write-Host ""
Write-Host "Dumping first SSTable with sstabledump:"
docker exec "cassandra-$Node" sh -c "/opt/cassandra/tools/bin/sstabledump '$first'"
