#Requires -Version 5.1
param(
  [ValidateSet("pods")]
  [string]$Demo = "pods",
  [ValidateSet("python", "java")]
  [string]$Lang = "python"
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
if ($Lang -eq "java") {
  $mvn = Get-Command mvn -ErrorAction SilentlyContinue
  $java = Get-Command java -ErrorAction SilentlyContinue
  if (-not $mvn -or -not $java) {
    Write-Host "Java walkthrough runs on the host (needs Maven, Java 17, kubectl on PATH)."
    Write-Host "  mvn -f client\java -q -B -DskipTests package"
    Write-Host "  java -jar client\java\target\k8s-lecture-client-1.0.jar"
    Write-Host "Python: .\scripts\run-client.ps1 -Demo pods"
    exit 1
  }
  mvn -f (Join-Path $Root "client\java") -q -B -DskipTests package | Out-Host
  java -jar (Join-Path $Root "client\java\target\k8s-lecture-client-1.0.jar")
  exit $LASTEXITCODE
}
python (Join-Path $Root "client\list_pods.py")
