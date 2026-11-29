# Developer guide — PostgreSQL / Citus (perspective 3)

You speak **SQL** on port **5432** (host **15432**). Python: `psycopg`. Java: `org.postgresql.Driver`. You do not implement WAL or shard placement.

Docker (this kit): `pg-primary` or `pg-coordinator`  
Host: `localhost:15432`  user `lecture`  password `lecture`  db `lecture`

## What the platform gives you

| You call | You get |
| --- | --- |
| `INSERT ... RETURNING id` | the generated key and row |
| `SELECT ...` | rows; on a replica, same committed snapshot once WAL has replayed |
| `BEGIN` / `COMMIT` | MVCC snapshot isolation (default `READ COMMITTED`) |
| Citus `INSERT` into `events` | coordinator hashes `user_id`, forwards to one shard |
| Write on a hot standby | error: read-only transaction |

## Walkthroughs

```powershell
.\scripts\run-client.ps1 -Demo sql
.\scripts\run-client.ps1 -Demo sql -Lang java
.\scripts\run-client.ps1 -Demo replica
.\scripts\run-client.ps1 -Demo citus
```

## Minimal Java

```java
Connection c = DriverManager.getConnection(
    "jdbc:postgresql://pg-primary:5432/lecture", "lecture", "lecture");
PreparedStatement ps = c.prepareStatement(
    "INSERT INTO app_ping (note) VALUES (?) RETURNING id");
ps.setString(1, "hello");
ResultSet rs = ps.executeQuery();
rs.next();
long id = rs.getLong(1);
```

## Minimal Python

```python
import psycopg
with psycopg.connect("host=pg-primary dbname=lecture user=lecture password=lecture") as conn:
    conn.execute("INSERT INTO users (username, email, city) VALUES (%s, %s, %s)",
                 ("ada", "ada@example.com", "delhi"))
    print(conn.execute("SELECT city FROM users WHERE username = %s", ("ada",)).fetchone())
```

## Citus from the app

**Zero extra API** if you only use SQL. `create_distributed_table` is an operator/DDL step (perspective 2). After that, `INSERT`/`SELECT` look like Postgres. Avoid cross-shard transactions that touch many `user_id`s in one `BEGIN` if you care about latency; the coordinator has to two-phase that.

## Streaming replica from the app

Use the primary for writes. Point read-only pool at replica host `localhost:15433` **knowing** it may lag. JDBC `readOnly=true` does not magically wait for replay.
