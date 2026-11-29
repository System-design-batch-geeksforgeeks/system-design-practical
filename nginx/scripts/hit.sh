
#!/usr/bin/env bash
set -euo pipefail

N="${1:-12}"
URL="${2:-http://localhost:18080/}"

echo "GET $URL x$N"

# Use a temporary file to collect server hits
tmpfile=$(mktemp)
trap 'rm -f "$tmpfile"' EXIT

for i in $(seq 1 "$N"); do
    body="$(curl -sf "$URL" || echo '{"server":"ERROR"}')"

    s="$(python3 -c \
      "import json,sys; print(json.loads(sys.argv[1]).get('server','?'))" \
      "$body" 2>/dev/null || echo "?")"

    echo "  $i  $s"
    echo "$s" >> "$tmpfile"
done

echo "--- counts ---"

sort "$tmpfile" | uniq -c | sort -k2
