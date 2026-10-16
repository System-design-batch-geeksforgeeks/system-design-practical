"""Columnar batch insert vs naive row loop. OLAP clients should send blocks, not one INSERT per event."""
import time

import clickhouse_connect

client = clickhouse_connect.get_client(host="ch-01", port=8123)
client.command(
    """
    CREATE TABLE IF NOT EXISTS lecture.client_batch
    (
        id UInt32,
        v Float64
    )
    ENGINE = MergeTree
    ORDER BY id
    """
)
client.command("TRUNCATE TABLE lecture.client_batch")

n = 20_000
ids = list(range(n))
vals = [i * 0.001 for i in ids]

t0 = time.perf_counter()
client.insert("lecture.client_batch", [ids, vals], column_names=["id", "v"], column_oriented=True)
batch_s = time.perf_counter() - t0
print(f"columnar batch insert {n} rows: {batch_s:.3f}s")

client.command("TRUNCATE TABLE lecture.client_batch")
t0 = time.perf_counter()
# Tiny row batches to show the anti-pattern without taking a minute
for start in range(0, 2000, 1):
    client.insert("lecture.client_batch", [[start, start * 0.001]])
row_s = time.perf_counter() - t0
print(f"2000 single-row inserts: {row_s:.3f}s")
print("The application talks SQL/HTTP. It does not pick tokens like Cassandra.")
print("Send columns in bulk. One INSERT per event is an OLTP habit.")
