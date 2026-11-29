"""Write on the primary, read on a hot standby. Streaming stack only."""
import os
import time

import psycopg

primary = os.environ.get("POSTGRES_HOST", "pg-primary")
replica = os.environ.get("POSTGRES_REPLICA_HOST", "pg-replica-1")

def connect(host):
    return psycopg.connect(f"host={host} port=5432 dbname=lecture user=lecture password=lecture")

with connect(primary) as p:
    rec = p.execute("SELECT pg_is_in_recovery() AS recovery, inet_server_addr()").fetchone()
    print("primary", rec)
    try:
        p.execute(
            "INSERT INTO users (username, email, city) VALUES (%s, %s, %s) ON CONFLICT DO NOTHING",
            ("dev-writer", "dev@example.com", "delhi"),
        )
        p.commit()
        print("wrote users.username=dev-writer on primary")
    except Exception as e:
        print("write skipped or failed (citus schema differs):", type(e).__name__, e)
        raise SystemExit("Run this demo on the streaming replica stack: ./scripts/cluster-up.sh") from e

time.sleep(1)
with connect(replica) as r:
    rec = r.execute("SELECT pg_is_in_recovery() AS recovery").fetchone()
    print("replica recovery", rec)
    row = r.execute("SELECT username, city FROM users WHERE username = %s", ("dev-writer",)).fetchone()
    print("replica saw", row)
    try:
        r.execute("INSERT INTO users (username, email, city) VALUES ('nope', 'x', 'x')")
        r.commit()
        print("UNEXPECTED: replica accepted a write")
    except Exception as e:
        print("replica write rejected (expected):", type(e).__name__)
print("Hot standby is read-only. Lag is WAL replay, not a second primary.")
