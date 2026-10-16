#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
LANG="${2:-python}"
if [[ "$LANG" == "java" ]]; then
  if ! command -v mvn >/dev/null 2>&1 || ! command -v java >/dev/null 2>&1; then
    echo "Java walkthrough runs on the host (needs Maven, Java 17, kubectl on PATH)."
    echo "  mvn -f client/java -q -B -DskipTests package"
    echo "  java -jar client/java/target/k8s-lecture-client-1.0.jar"
    echo "Python fallback: $0 pods"
    exit 1
  fi
  mvn -f "$ROOT/client/java" -q -B -DskipTests package
  java -jar "$ROOT/client/java/target/k8s-lecture-client-1.0.jar"
  exit 0
fi
python3 "$ROOT/client/list_pods.py"
