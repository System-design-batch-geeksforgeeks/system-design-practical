#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$auth = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("admin:lecture"))
$j = Invoke-RestMethod -Uri "http://localhost:8082/job/lecture-pipeline/lastBuild/api/json?tree=number,result,building,url" -Headers @{ Authorization = "Basic $auth" }
Write-Host ("#{0} building={1} result={2} {3}" -f $j.number, $j.building, $j.result, $j.url)
