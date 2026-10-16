#Requires -Version 5.1
param(
  [Parameter(Mandatory = $true)]
  [ValidateSet("keyed", "group", "acks", "commit", "admin", "producer", "consumer")]
  [string]$Demo,
  [ValidateSet("python", "java")]
  [string]$Lang = "python"
)
$ErrorActionPreference = "Stop"
$Root = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $Root
. (Join-Path $PSScriptRoot "lib-kafka.ps1")

$composeFile = if (Test-KafkaKraft) { "docker-compose.kraft.yml" } else { "docker-compose.zookeeper.yml" }

if ($Lang -eq "java") {
  $cls = switch ($Demo) {
    "admin" { "lecture.kafka.AdminWalkthrough" }
    "producer" { "lecture.kafka.ProducerWalkthrough" }
    "consumer" { "lecture.kafka.ConsumerWalkthrough" }
    "keyed" { "lecture.kafka.KeyedWalkthrough" }
    default { throw "java demos: admin, producer, consumer, keyed" }
  }
  docker compose -f $composeFile --profile java build lecture-java | Out-Host
  docker compose -f $composeFile --profile java run --rm lecture-java $cls
  exit $LASTEXITCODE
}

docker compose -f $composeFile --profile client build lecture-client | Out-Host
$py = switch ($Demo) {
  "keyed" { "keyed_partition.py" }
  "group" { "consumer_group.py" }
  "acks" { "acks_demo.py" }
  "commit" { "commit_demo.py" }
  "admin" { "admin_walkthrough.py" }
  "producer" { "producer_walkthrough.py" }
  "consumer" { "consumer_walkthrough.py" }
}
docker compose -f $composeFile --profile client run --rm lecture-client python $py
