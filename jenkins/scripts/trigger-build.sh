#!/usr/bin/env bash
set -euo pipefail
FAIL="${1:-false}"
CRUMB=$(curl -sS -u admin:lecture \
  'http://localhost:8082/crumbIssuer/api/xml?xpath=concat(//crumbRequestField,":",//crumb)')
curl -sS -X POST -u admin:lecture -H "$CRUMB" \
  "http://localhost:8082/job/lecture-pipeline/buildWithParameters?FAIL_FLAKY=${FAIL}"
echo
echo "Queued FAIL_FLAKY=${FAIL}. Watch http://localhost:8082/job/lecture-pipeline"
echo "Status: ./scripts/build-status.sh"
