-- Run on the coordinator after workers are up. Citus image already CREATE EXTENSION citus.

DO $$
BEGIN
  PERFORM citus_set_coordinator_host('pg-coordinator', 5432);
EXCEPTION
  WHEN OTHERS THEN
    RAISE NOTICE 'coordinator host: %', SQLERRM;
END $$;

SELECT citus_add_node('pg-worker-1', 5432)
WHERE NOT EXISTS (SELECT 1 FROM pg_dist_node WHERE nodename = 'pg-worker-1');

SELECT citus_add_node('pg-worker-2', 5432)
WHERE NOT EXISTS (SELECT 1 FROM pg_dist_node WHERE nodename = 'pg-worker-2');

CREATE TABLE IF NOT EXISTS cities (
  city TEXT PRIMARY KEY,
  country TEXT NOT NULL
);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_dist_partition WHERE logicalrelid = 'cities'::regclass
  ) THEN
    PERFORM create_reference_table('cities');
  END IF;
END $$;

INSERT INTO cities (city, country) VALUES
  ('delhi', 'IN'),
  ('mumbai', 'IN'),
  ('berlin', 'DE')
ON CONFLICT (city) DO NOTHING;

CREATE TABLE IF NOT EXISTS events (
  user_id INT NOT NULL,
  city TEXT NOT NULL,
  metric DOUBLE PRECISION NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_dist_partition WHERE logicalrelid = 'events'::regclass
  ) THEN
    PERFORM create_distributed_table('events', 'user_id');
  END IF;
END $$;

INSERT INTO events (user_id, city, metric)
SELECT gs % 50,
       (ARRAY['delhi', 'mumbai', 'berlin'])[1 + (gs % 3)],
       (random() * 100)::numeric(6, 2)
FROM generate_series(1, 600) AS gs;
