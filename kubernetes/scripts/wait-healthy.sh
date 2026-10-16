#!/usr/bin/env bash
set -euo pipefail
TIMEOUT_SEC="${1:-180}"
echo "Waiting for deployment/web available..."
kubectl -n lecture wait --for=condition=available --timeout="${TIMEOUT_SEC}s" deploy/web
echo "Ready."
