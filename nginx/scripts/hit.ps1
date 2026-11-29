#Requires -Version 5.1
param(
  [int]$N = 12,
  [string]$Url = "http://localhost:18080/"
)
$ErrorActionPreference = "Continue"
Write-Host "GET $Url  x$N"
$counts = @{}
for ($i = 1; $i -le $N; $i++) {
  try {
    $j = Invoke-RestMethod -Uri $Url
    $s = [string]$j.server
  } catch {
    $s = "ERROR"
  }
  Write-Host "  $i  $s"
  if (-not $counts.ContainsKey($s)) { $counts[$s] = 0 }
  $counts[$s]++
}
Write-Host "--- counts ---"
$counts.GetEnumerator() | Sort-Object Name | ForEach-Object { Write-Host ("  {0}  {1}" -f $_.Name, $_.Value) }
