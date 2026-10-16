#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
kubectl apply -f manifests/
echo "Applied manifests/ in namespace lecture."
