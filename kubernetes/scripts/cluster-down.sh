#!/usr/bin/env bash
set -euo pipefail
echo "Deleting kind cluster 'lecture'..."
kind delete cluster --name lecture
echo "Gone."
