#!/usr/bin/env bash
set -euo pipefail
need() { command -v "$1" >/dev/null || { echo "missing $1 — see docs/00-windows-prerequisites.md"; exit 1; }; }
need kind
need kubectl
docker info >/dev/null || { echo "Docker is not running"; exit 1; }
