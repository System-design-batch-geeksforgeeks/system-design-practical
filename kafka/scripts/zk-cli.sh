#!/usr/bin/env bash
set -euo pipefail
echo "Interactive zkCli on zookeeper-1 (ZK mode only)."
exec docker exec -it zookeeper-1 zookeeper-shell zookeeper-1:2181
