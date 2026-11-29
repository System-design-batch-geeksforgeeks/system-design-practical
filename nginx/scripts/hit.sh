#!/usr/bin/env bash
set -euo pipefail
N="${1:-12}"
URL="${2:-http://localhost:18080/}"
echo "GET $URL  x$N"
declare -A c=()
for i in $(seq 1 "$N"); do
  body="$(curl -sf "$URL" || echo '{"server":"ERROR"}')"
  s="$(python3 -c "import json,sys; print(json.loads(sys.argv[1]).get('server','?'))" "$body" 2>/dev/null || echo "?")"
  echo "  $i  $s"
  c[$s]=$(( ${c[$s]:-0} + 1 ))
done
echo "--- counts ---"
for k in $(printf '%s\n' "${!c[@]}" | sort); do
  echo "  $k  ${c[$k]}"
done
