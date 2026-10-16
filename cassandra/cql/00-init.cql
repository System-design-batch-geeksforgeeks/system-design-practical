-- Lecture schema. Load after all nodes show UN in nodetool status.
--   docker exec -i cassandra-1 cqlsh < cql/00-init.cql

CREATE KEYSPACE IF NOT EXISTS lecture
  WITH replication = {
    'class': 'SimpleStrategy',
    'replication_factor': 3
  }
  AND durable_writes = true;

-- Partition key = username. Used for hashing, routing, replication labs.
CREATE TABLE IF NOT EXISTS lecture.users (
  username text PRIMARY KEY,
  email text,
  full_name text,
  city text
);

-- Wide partition for LSM flush / compaction / tombstone demos.
CREATE TABLE IF NOT EXISTS lecture.sensor_readings (
  device_id text,
  reading_ts timestamp,
  temperature double,
  note text,
  PRIMARY KEY (device_id, reading_ts)
) WITH CLUSTERING ORDER BY (reading_ts DESC)
  AND compaction = {
    'class': 'SizeTieredCompactionStrategy',
    'min_threshold': 4,
    'max_threshold': 32
  };

-- LWT unique constraint pattern (IF NOT EXISTS).
CREATE TABLE IF NOT EXISTS lecture.unique_emails (
  email text PRIMARY KEY,
  username text,
  registered_at timestamp
);

-- LWT compare-and-set (IF balance = ...).
CREATE TABLE IF NOT EXISTS lecture.accounts (
  account_id text PRIMARY KEY,
  balance int,
  owner text
);
