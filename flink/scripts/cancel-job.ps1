#Requires -Version 5.1
param(
  [Parameter(Mandatory = $true)]
  [string]$JobId
)
$ErrorActionPreference = "Stop"
docker exec flink-jobmanager flink cancel $JobId
