#Requires -Version 5.1
param(
  [ValidateSet("01", "02", "03", "04")]
  [string]$Node = "01"
)
$ErrorActionPreference = "Stop"
docker exec -it "ch-$Node" clickhouse-client
