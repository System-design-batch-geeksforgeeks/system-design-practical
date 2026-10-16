# Developer guide — ClickHouse (perspective 3)

SQL over **HTTP :8123** (or native :9000 / host 9100). Python: `clickhouse-connect`. Java: `clickhouse-jdbc`.

Docker HTTP: `ch-01:8123`. Host: `http://localhost:8123`.

## What you get

| Call | Result |
| --- | --- |
| `INSERT INTO lecture.events_local ...` | written on that replica; replicates |
| `INSERT INTO lecture.events ...` | Distributed router hashes `city` |
| `SELECT city, count() ... GROUP BY city` | columnar aggregation; Pretty/JSON/TabSeparated formats |
| HTTP `?query=` | plain text by default; `FORMAT JSONEachRow` for apps |
| JDBC `ResultSet` | rows; still a column store underneath |

## Walkthroughs

```powershell
.\scripts\run-client.ps1 -Demo sql
.\scripts\run-client.ps1 -Demo aggregate
.\scripts\run-client.ps1 -Demo replica
.\scripts\run-client.ps1 -Demo batch
.\scripts\run-client.ps1 -Demo sql -Lang java
```

`sql` prints GROUP BY and a sample of `EXPLAIN`. `batch` contrasts columnar insert vs row loop.

## Minimal Java (JDBC)

```java
Connection c = DriverManager.getConnection("jdbc:clickhouse://ch-01:8123/lecture");
try (Statement s = c.createStatement();
     ResultSet rs = s.executeQuery("SELECT city, count() n FROM events GROUP BY city")) {
  while (rs.next()) System.out.println(rs.getString(1) + " " + rs.getLong(2));
}
```

Prefer **block inserts** (`PreparedStatement` batches or the Java client column API), not one INSERT per event.

## Pitfalls

- `ALTER DELETE` is a mutation, not OLTP.
- Querying only `events_local` on one node after a Distributed insert to shard 2 will miss rows.
- Native port on the host is **9100**, not 9000.
