#!/usr/bin/env bash
set -euo pipefail
curl -sS -u admin:lecture "http://localhost:8082/job/lecture-pipeline/lastBuild/api/json?tree=number,result,building,url" || true
echo
