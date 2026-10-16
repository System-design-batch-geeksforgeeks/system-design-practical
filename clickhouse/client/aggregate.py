"""GROUP BY on a column store. PREWHERE uses the ORDER BY prefix (city)."""
import clickhouse_connect

client = clickhouse_connect.get_client(host="ch-01", port=8123)

print("=== GROUP BY city ===")
rows = client.query(
    """
    SELECT city, count() AS n, round(avg(metric), 3) AS avg_metric
    FROM lecture.events
    GROUP BY city
    ORDER BY n DESC
    """
)
print(rows.column_names)
for row in rows.result_rows:
    print(f"  {row}")

print("=== PREWHERE city = 'delhi' (ORDER BY prefix) ===")
explain = client.command(
    """
    EXPLAIN indexes = 1
    SELECT count() FROM lecture.events_local PREWHERE city = 'delhi'
    """
)
print(explain)
print("ORDER BY (city, event_time) is a sparse primary index on disk, not 'sort the result set'.")
