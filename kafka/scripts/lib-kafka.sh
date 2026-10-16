#!/usr/bin/env bash
# Shared helpers. Source from other scripts: ROOT must be set, cwd = kit root.
kafka_is_kraft() {
  docker exec kafka-1 test -x /opt/kafka/bin/kafka-topics.sh 2>/dev/null
}

kafka_topics() {
  if kafka_is_kraft; then
    docker exec kafka-1 /opt/kafka/bin/kafka-topics.sh --bootstrap-server kafka-1:9092 "$@"
  else
    docker exec kafka-1 kafka-topics --bootstrap-server kafka-1:9092 "$@"
  fi
}

kafka_consumer_groups() {
  if kafka_is_kraft; then
    docker exec kafka-1 /opt/kafka/bin/kafka-consumer-groups.sh --bootstrap-server kafka-1:9092 "$@"
  else
    docker exec kafka-1 kafka-consumer-groups --bootstrap-server kafka-1:9092 "$@"
  fi
}

stop_other_kafka() {
  docker compose -f docker-compose.kraft.yml --profile ui --profile client --profile java down 2>/dev/null || true
  docker compose -f docker-compose.zookeeper.yml --profile ui --profile client --profile java down 2>/dev/null || true
}
