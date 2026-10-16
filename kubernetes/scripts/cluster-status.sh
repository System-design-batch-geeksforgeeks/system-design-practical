#!/usr/bin/env bash
set -euo pipefail
echo "=== kind nodes (docker) ==="
kind get nodes --name lecture 2>/dev/null || true
echo
echo "=== kubectl nodes ==="
kubectl get nodes -o wide
echo
echo "=== pods / rs / svc ==="
kubectl -n lecture get deploy,rs,pods,svc,cm,secret -o wide
echo
echo "curl http://localhost:30080"
curl -sf http://localhost:30080 | head -20 || true
