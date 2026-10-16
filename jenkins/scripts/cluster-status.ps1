#Requires -Version 5.1
$ErrorActionPreference = "Continue"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
Write-Host "=== compose ==="
docker compose ps
Write-Host ""
$auth = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("admin:lecture"))
try {
  $j = Invoke-RestMethod -Uri "http://localhost:8082/job/lecture-pipeline/api/json" -Headers @{ Authorization = "Basic $auth" }
  Write-Host ("lastBuild={0} color={1}" -f $j.lastBuild.number, $j.color)
} catch {
  Write-Host "job API not ready"
}
Write-Host "UI: http://localhost:8082"
