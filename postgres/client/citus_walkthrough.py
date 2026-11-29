"""Citus: workers, shards, a distributed query. Coordinator host only."""
import os

import psycopg

host = os.environ.get("POSTGRES_HOST", "pg-coordinator")
with psycopg.connect(f"host={host} port=5432 dbname=lecture user=lecture password=lecture") as conn:
    try:
        ver = conn.execute("SELECT citus_version()").fetchone()
    except Exception as e:
        raise SystemExit("Citus not loaded. ./scripts/cluster-up-citus.sh then load-schema.") from e
    print("citus_version", ver[0])
    print("workers:")
    for r in conn.execute("SELECT * FROM citus_get_active_worker_nodes()").fetchall():
        print(" ", r)
    print("sample shards:")
    for r in conn.execute(
        "SELECT logicalrelid::text, shardid FROM pg_dist_shard ORDER BY 2 LIMIT 8"
    ).fetchall():
        print(" ", r)
    rows = conn.execute(
        "SELECT city, count(*) AS n, round(avg(metric)::numeric, 2) AS avg_m "
        "FROM events GROUP BY city ORDER BY n DESC"
    ).fetchall()
    print("GROUP BY city (coordinator plans; workers execute):")
    for r in rows:
        print(" ", r)
    conn.execute("INSERT INTO events (user_id, city, metric) VALUES (7, 'delhi', 1.5)")
    conn.commit()
    print("insert routed by hash(user_id=7) to one shard")
print("Apps still speak SQL to the coordinator. Shards are infra, not a client API.")
