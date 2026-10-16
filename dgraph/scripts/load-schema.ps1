#Requires -Version 5.1
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
Write-Host "Altering schema..."
docker run --rm --network lecture-dgraph -v "${Root}/schema:/schema" curlimages/curl:8.5.0 `
  curl -sf http://alpha1:8080/alter --data-binary '@/schema/00-schema.dql'
Write-Host ""
Write-Host "Mutating seed graph..."
docker run --rm --network lecture-dgraph -v "${Root}/schema:/schema" curlimages/curl:8.5.0 `
  curl -sf "http://alpha1:8080/mutate?commitNow=true" `
    -H "Content-Type: application/rdf" `
    --data-binary '@/schema/01-seed.dql'
Write-Host ""
Write-Host "Next: .\scripts\run-client.ps1 -Demo fof"
