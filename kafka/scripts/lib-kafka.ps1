#Requires -Version 5.1
function Stop-OtherKafka {
  docker compose -f docker-compose.kraft.yml --profile ui --profile client --profile java down 2>$null
  docker compose -f docker-compose.zookeeper.yml --profile ui --profile client --profile java down 2>$null
}

function Test-KafkaKraft {
  docker exec kafka-1 test -x /opt/kafka/bin/kafka-topics.sh 2>$null
  return ($LASTEXITCODE -eq 0)
}

function Invoke-KafkaTopics {
  param([Parameter(ValueFromRemainingArguments = $true)]$Args)
  if (Test-KafkaKraft) {
    docker exec kafka-1 /opt/kafka/bin/kafka-topics.sh --bootstrap-server kafka-1:9092 @Args
  } else {
    docker exec kafka-1 kafka-topics --bootstrap-server kafka-1:9092 @Args
  }
}
