#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "=== compose ==="
docker compose ps
echo
echo "=== zero /state (tablet assignment) ==="
docker run --rm --network lecture-dgraph curlimages/curl:8.5.0 curl -sf http://zero:6080/state || true
echo
echo "Ratel http://localhost:8000  Alpha http://localhost:8080  Alpha2 http://localhost:8083"
