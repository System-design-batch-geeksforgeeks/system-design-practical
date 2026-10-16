#Requires -Version 5.1
$ErrorActionPreference = "Stop"
Write-Host "Deleting kind cluster 'lecture'..."
kind delete cluster --name lecture
Write-Host "Gone."
