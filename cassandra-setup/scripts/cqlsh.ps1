#Requires -Version 5.1
param(
  [ValidateSet("1", "2", "3", "4", "5")]
  [string]$Node = "1"
)
docker exec -it "cassandra-$Node" cqlsh
