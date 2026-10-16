#!/usr/bin/env bash
set -euo pipefail
docker compose ps
echo
docker exec cassandra-1 nodetool status
echo
docker exec cassandra-1 nodetool describecluster
