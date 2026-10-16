-- Event-time + watermark. Datagen supplies a timestamp column.
SET 'execution.runtime-mode' = 'streaming';
SET 'parallelism.default' = '2';

CREATE TABLE events (
  id BIGINT,
  event_ts TIMESTAMP(3),
  WATERMARK FOR event_ts AS event_ts - INTERVAL '2' SECOND
) WITH (
  'connector' = 'datagen',
  'rows-per-second' = '5',
  'fields.id.kind' = 'sequence',
  'fields.id.start' = '1',
  'fields.id.end' = '1000000'
);

CREATE TABLE late_print (
  wstart TIMESTAMP(3),
  cnt BIGINT
) WITH (
  'connector' = 'print'
);

INSERT INTO late_print
SELECT TUMBLE_START(event_ts, INTERVAL '5' SECOND), COUNT(*)
FROM events
GROUP BY TUMBLE(event_ts, INTERVAL '5' SECOND);
