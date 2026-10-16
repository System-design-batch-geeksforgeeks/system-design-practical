-- Streaming SQL with processing-time windows. Submitted via sql-client.
SET 'execution.runtime-mode' = 'streaming';
SET 'sql-client.execution.result-mode' = 'tableau';
SET 'parallelism.default' = '2';

CREATE TABLE sensor_src (
  id BIGINT,
  ts AS PROCTIME()
) WITH (
  'connector' = 'datagen',
  'rows-per-second' = '8',
  'fields.id.kind' = 'random',
  'fields.id.min' = '1',
  'fields.id.max' = '20'
);

CREATE TABLE window_print (
  window_start TIMESTAMP(3),
  cnt BIGINT
) WITH (
  'connector' = 'print'
);

INSERT INTO window_print
SELECT
  TUMBLE_START(ts, INTERVAL '5' SECOND) AS window_start,
  COUNT(*) AS cnt
FROM sensor_src
GROUP BY TUMBLE(ts, INTERVAL '5' SECOND);
