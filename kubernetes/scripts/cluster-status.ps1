#Requires -Version 5.1
$ErrorActionPreference = "Continue"
Write-Host "=== kind nodes (docker) ==="
kind get nodes --name lecture
Write-Host ""
Write-Host "=== kubectl nodes ==="
kubectl get nodes -o wide
Write-Host ""
Write-Host "=== lecture namespace ==="
kubectl -n lecture get deploy,rs,pods,svc,cm,secret -o wide
Write-Host ""
Write-Host "GET http://localhost:30080"
try {
  (Invoke-WebRequest -UseBasicParsing http://localhost:30080).Content
} catch {
  Write-Host "curl failed (mapping or not ready)"
}
