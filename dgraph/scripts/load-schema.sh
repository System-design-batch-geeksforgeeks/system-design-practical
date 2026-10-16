#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
echo "Altering schema..."
docker run --rm --network lecture-dgraph -v "$ROOT/schema:/schema" curlimages/curl:8.5.0 \
  curl -sf http://alpha1:8080/alter --data-binary @/schema/00-schema.dql
echo
echo "Mutating seed graph..."
docker run --rm --network lecture-dgraph -v "$ROOT/schema:/schema" curlimages/curl:8.5.0 \
  curl -sf "http://alpha1:8080/mutate?commitNow=true" \
    -H "Content-Type: application/rdf" \
    --data-binary @/schema/01-seed.dql
echo
echo "Next: ./scripts/run-client.sh fof"
