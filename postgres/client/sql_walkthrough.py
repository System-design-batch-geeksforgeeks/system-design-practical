"""Application-facing SQL: connect, insert, select, transaction. What you get back."""
import os

import psycopg

host = os.environ.get("POSTGRES_HOST", "pg-primary")
with psycopg.connect(f"host={host} port=5432 dbname=lecture user=lecture password=lecture") as conn:
    conn.execute("SELECT 1")
    print("ping ok via", host)
    with conn.transaction():
        conn.execute(
            "CREATE TABLE IF NOT EXISTS app_ping (id BIGSERIAL PRIMARY KEY, note TEXT, at TIMESTAMPTZ DEFAULT now())"
        )
        cur = conn.execute(
            "INSERT INTO app_ping (note) VALUES (%s) RETURNING id, at",
            ("java-or-python-walkthrough",),
        )
        row = cur.fetchone()
        print("INSERT RETURNING id=%s at=%s" % (row[0], row[1]))
    rows = conn.execute("SELECT id, note, at FROM app_ping ORDER BY id DESC LIMIT 3").fetchall()
    for r in rows:
        print(" ", r)
print("psycopg3. RETURNING is the app-visible write receipt. There is no coordinator token map.")
