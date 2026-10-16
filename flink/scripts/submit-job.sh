#!/usr/bin/env bash
set -euo pipefail
JOB="${1:-wordcount}"
case "$JOB" in
  wordcount)
    if docker exec flink-jobmanager test -f /opt/flink/examples/streaming/WordCount.jar; then
      docker exec flink-jobmanager flink run -d /opt/flink/examples/streaming/WordCount.jar
    else
      echo "WordCount.jar not in this image; submitting windows SQL instead."
      docker exec -it flink-jobmanager /opt/flink/bin/sql-client.sh -f /opt/flink/usrlib/datagen-windows.sql
    fi
    ;;
  windows)
    echo "SQL client stays attached so you can see PRINT sink. Ctrl+C cancels the client, not always the job."
    docker exec -it flink-jobmanager /opt/flink/bin/sql-client.sh -f /opt/flink/usrlib/datagen-windows.sql
    ;;
  watermarks)
    docker exec -it flink-jobmanager /opt/flink/bin/sql-client.sh -f /opt/flink/usrlib/watermarks.sql
    ;;
  java)
    ROOT="$(cd "$(dirname "$0")/.." && pwd)"
    docker build -t lecture-flink-job "$ROOT/client/java"
    docker rm -f lecture-flink-job-tmp 2>/dev/null || true
    docker create --name lecture-flink-job-tmp lecture-flink-job
    docker cp lecture-flink-job-tmp:/opt/flink/usrlib/lecture-wordcount.jar "$ROOT/jobs/lecture-wordcount.jar"
    docker rm lecture-flink-job-tmp
    docker exec flink-jobmanager flink run -d /opt/flink/usrlib/lecture-wordcount.jar
    ;;
  *)
    echo "usage: submit-job.sh wordcount|windows|watermarks|java"
    exit 1
    ;;
esac
echo "List: ./scripts/list-jobs.sh   UI: http://localhost:8081"
