#Requires -Version 5.1
$ErrorActionPreference = "Stop"
foreach ($cmd in @("kind", "kubectl")) {
  if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
    throw "missing $cmd — see docs/00-windows-prerequisites.md"
  }
}
docker info 2>$null | Out-Null
if ($LASTEXITCODE -ne 0) { throw "Docker is not running" }
