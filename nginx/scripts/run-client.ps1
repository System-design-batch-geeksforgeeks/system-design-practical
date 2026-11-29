#Requires -Version 5.1
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet("hit", "hash", "leastconn", "custom")]
  [string]$Demo,
  [ValidateSet("python", "java")]
  [string]$Lang = "python"
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
$composeArgs = @()
$ver = docker exec nginx-lb nginx -v 2>&1 | Out-String
if ($ver -match "openresty") {
  $composeArgs = @("-f", "docker-compose.openresty.yml")
}
if ($Lang -eq "java") {
  if ($Demo -ne "hit") { throw "java demos: hit" }
  docker compose @composeArgs --profile java build lecture-java | Out-Host
  docker compose @composeArgs --profile java run --rm lecture-java lecture.nginx.HitWalkthrough
  exit $LASTEXITCODE
}
docker compose @composeArgs --profile client build lecture-client | Out-Host
switch ($Demo) {
  "hit" { docker compose @composeArgs --profile client run --rm lecture-client python hit_walkthrough.py }
  "hash" { docker compose @composeArgs --profile client run --rm lecture-client python hash_walkthrough.py }
  "leastconn" { docker compose @composeArgs --profile client run --rm lecture-client python leastconn_walkthrough.py }
  "custom" { docker compose @composeArgs --profile client run --rm lecture-client python custom_walkthrough.py }
}
