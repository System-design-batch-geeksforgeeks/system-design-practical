#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
mkdir -p data/zero data/alpha1 data/alpha2
echo "Starting Dgraph Zero + 2 Alphas + Ratel..."
docker compose up -d zero alpha1 alpha2 ratel
"$ROOT/scripts/wait-healthy.sh"
echo
"$ROOT/scripts/cluster-status.sh"
echo "Ratel: http://localhost:8000  (connect to http://localhost:8080)"
echo "Next: ./scripts/load-schema.sh"
