param(
    [string]$Keyspace,
    [string]$Table,
    [int]$Node = 1
)

$ErrorActionPreference = "Stop"

if (-not $Keyspace -or -not $Table) {
    Write-Host "Usage: .\scripts\dump-sstable.ps1 -Keyspace lecture -Table users -Node 1"
    exit 1
}

$container = "cassandra-$Node"

Write-Host "Checking SSTables for $Keyspace.$Table on $container..."

# Flush the memtable so recent writes are persisted to SSTables.
docker exec $container nodetool flush $Keyspace $Table

# Find the first Data.db file inside the table directory.
$first = docker exec $container sh -c "find /var/lib/cassandra/data/$Keyspace/$Table-* -name '*-Data.db' | head -n 1"

if (-not $first) {
    Write-Host "No Data.db found."
    Write-Host "The table may be empty or the data directory may be different."
    exit 1
}

$first = $first.Trim()

Write-Host "Dumping SSTable: $first"

# Pass the path as an argument instead of nesting PowerShell quotes.
docker exec $container /opt/cassandra/tools/bin/sstabledump $first