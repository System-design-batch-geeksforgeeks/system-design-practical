"""SQL walkthrough: GROUP BY + FORMAT insight."""
import clickhouse_connect

c = clickhouse_connect.get_client(host="ch-01", port=8123)
print("ping", c.command("SELECT 1"))
rows = c.query(
    "SELECT city, count() AS n, round(avg(metric), 2) AS avg_m "
    "FROM lecture.events GROUP BY city ORDER BY n DESC"
)
print(rows.column_names)
for r in rows.result_rows:
    print(" ", r)
print("HTTP SQL. FORMAT in clickhouse-client can be Pretty/JSONEachRow/CSV.")
