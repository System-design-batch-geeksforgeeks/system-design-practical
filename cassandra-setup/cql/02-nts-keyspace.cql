-- Run only after dc2 nodes (cassandra-4, cassandra-5) are UN.
-- See docs/04-replication-strategies.md.

CREATE KEYSPACE IF NOT EXISTS lecture_nts
  WITH replication = {
    'class': 'NetworkTopologyStrategy',
    'dc1': 3,
    'dc2': 2
  }
  AND durable_writes = true;

CREATE TABLE IF NOT EXISTS lecture_nts.users (
  username text PRIMARY KEY,
  email text,
  city text
);

INSERT INTO lecture_nts.users (username, email, city)
VALUES ('shashank', 'shashank@example.com', 'Bangalore');
INSERT INTO lecture_nts.users (username, email, city)
VALUES ('sanket', 'sanket@example.com', 'Jabalpur');
