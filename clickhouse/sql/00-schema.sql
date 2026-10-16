CREATE DATABASE IF NOT EXISTS lecture ON CLUSTER lecture;

CREATE TABLE IF NOT EXISTS lecture.events_local ON CLUSTER lecture
(
    event_time DateTime,
    city LowCardinality(String),
    device_id UInt32,
    metric Float64
)
ENGINE = ReplicatedMergeTree('/clickhouse/tables/{shard}/events', '{replica}')
PARTITION BY toYYYYMM(event_time)
ORDER BY (city, event_time)
SETTINGS index_granularity = 8192;

CREATE TABLE IF NOT EXISTS lecture.events ON CLUSTER lecture
AS lecture.events_local
ENGINE = Distributed(lecture, lecture, events_local, cityHash64(city));
