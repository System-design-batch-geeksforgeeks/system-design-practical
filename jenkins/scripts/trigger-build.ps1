#Requires -Version 5.1
param(
  [switch]$FailFlaky
)
$ErrorActionPreference = "Stop"
$authHeader = @{ Authorization = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("admin:lecture")) }
$crumbXml = Invoke-RestMethod -Uri "http://localhost:8082/crumbIssuer/api/xml?xpath=concat(//crumbRequestField,%22:%22,//crumb)" -Headers $authHeader
# Invoke-RestMethod may return the string directly
$crumbLine = [string]$crumbXml
if ($crumbLine -notmatch ":") {
  $crumbLine = [string]$crumbXml.InnerText
}
$parts = $crumbLine.Split(":", 2)
$headers = $authHeader.Clone()
$headers[$parts[0]] = $parts[1]
$fail = if ($FailFlaky) { "true" } else { "false" }
Invoke-WebRequest -UseBasicParsing -Method POST -Headers $headers `
  -Uri "http://localhost:8082/job/lecture-pipeline/buildWithParameters?FAIL_FLAKY=$fail" | Out-Null
Write-Host "Queued FAIL_FLAKY=$fail. Watch http://localhost:8082/job/lecture-pipeline"
