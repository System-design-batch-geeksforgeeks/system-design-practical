#Requires -Version 5.1
param(
  [ValidateSet("wordcount", "windows", "watermarks", "java")]
  [string]$Job = "wordcount"
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
switch ($Job) {
  "wordcount" {
    docker exec flink-jobmanager test -f /opt/flink/examples/streaming/WordCount.jar
    if ($LASTEXITCODE -eq 0) {
      docker exec flink-jobmanager flink run -d /opt/flink/examples/streaming/WordCount.jar
    } else {
      Write-Host "WordCount.jar not in this image; submitting windows SQL instead."
      docker exec -it flink-jobmanager /opt/flink/bin/sql-client.sh -f /opt/flink/usrlib/datagen-windows.sql
    }
  }
  "windows" {
    Write-Host "SQL client stays attached so you can see PRINT sink."
    docker exec -it flink-jobmanager /opt/flink/bin/sql-client.sh -f /opt/flink/usrlib/datagen-windows.sql
  }
  "watermarks" {
    docker exec -it flink-jobmanager /opt/flink/bin/sql-client.sh -f /opt/flink/usrlib/watermarks.sql
  }
  "java" {
    docker build -t lecture-flink-job (Join-Path $Root "client/java")
    docker rm -f lecture-flink-job-tmp 2>$null
    docker create --name lecture-flink-job-tmp lecture-flink-job
    docker cp lecture-flink-job-tmp:/opt/flink/usrlib/lecture-wordcount.jar (Join-Path $Root "jobs/lecture-wordcount.jar")
    docker rm lecture-flink-job-tmp
    docker exec flink-jobmanager flink run -d /opt/flink/usrlib/lecture-wordcount.jar
  }
}
Write-Host "List: .\scripts\list-jobs.ps1   UI: http://localhost:8081"
