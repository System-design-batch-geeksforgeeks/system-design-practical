#Requires -Version 5.1
param(
  [ValidateSet("1", "2", "3", "4", "5")]
  [string]$Node = "1",
  [string]$Pattern = "Handshaking|is now UP|is now DOWN|JOINING|NORMAL|Unable to gossip|Out of range"
)
docker logs -f "cassandra-$Node" 2>&1 | Select-String -Pattern $Pattern
