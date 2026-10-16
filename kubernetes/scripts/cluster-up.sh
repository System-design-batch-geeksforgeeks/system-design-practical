#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
"$ROOT/scripts/check-prereqs.sh"
echo "Creating kind cluster 'lecture' (1 control-plane + 2 workers)..."
if kind get clusters 2>/dev/null | grep -qx lecture; then
  echo "Cluster already exists."
else
  kind create cluster --config kind-config.yaml --wait 180s
fi
"$ROOT/scripts/apply-demo.sh"
"$ROOT/scripts/wait-healthy.sh"
echo
"$ROOT/scripts/cluster-status.sh"
echo "App: http://localhost:30080"
