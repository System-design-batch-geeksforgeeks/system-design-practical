INSERT INTO users (username, email, city) VALUES
  ('alice', 'alice@example.com', 'delhi'),
  ('bob', 'bob@example.com', 'mumbai'),
  ('carol', 'carol@example.com', 'berlin')
ON CONFLICT (username) DO NOTHING;

INSERT INTO events (username, city, metric)
SELECT u.username,
       u.city,
       (random() * 100)::numeric(6, 2)
FROM users u,
     generate_series(1, 200);
