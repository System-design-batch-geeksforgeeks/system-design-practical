#Requires -Version 5.1
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet("cache", "pubsub", "streams", "cluster", "commands")]
  [string]$Demo,
  [ValidateSet("python", "java")]
  [string]$Lang = "python"
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root

$composeArgs = @()
docker exec redis-c1 redis-cli ping 2>$null | Out-Null
if ($LASTEXITCODE -eq 0) {
  $composeArgs = @("-f", "docker-compose.cluster.yml")
}

if ($Lang -eq "java") {
  $cls = switch ($Demo) {
    "commands" { "lecture.redis.CommandsWalkthrough" }
    "cache" { "lecture.redis.CacheWalkthrough" }
    default { throw "java demos: commands, cache (replica stack)" }
  }
  docker compose --profile java build lecture-java | Out-Host
  docker compose --profile java run --rm lecture-java $cls
  exit $LASTEXITCODE
}

docker compose @composeArgs --profile client build lecture-client | Out-Host
switch ($Demo) {
  "cache" { docker compose @composeArgs --profile client run --rm lecture-client python cache_aside.py }
  "pubsub" { docker compose @composeArgs --profile client run --rm lecture-client python pubsub_demo.py }
  "streams" { docker compose @composeArgs --profile client run --rm lecture-client python stream_demo.py }
  "cluster" { docker compose @composeArgs --profile client run --rm lecture-client python cluster_slots.py }
  "commands" { docker compose @composeArgs --profile client run --rm lecture-client python commands_walkthrough.py }
}
