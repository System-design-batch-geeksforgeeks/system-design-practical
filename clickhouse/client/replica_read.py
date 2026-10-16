"""Insert on ch-01, read from ch-02. Replication is async via Keeper; both replicas share one shard."""
import time

import clickhouse_connect

a = clickhouse_connect.get_client(host="ch-01", port=8123)
b = clickhouse_connect.get_client(host="ch-02", port=8123)

marker = int(time.time())
a.command(
    f"INSERT INTO lecture.events_local VALUES (now(), 'replica-lab', 1, {marker})"
)
print(f"inserted metric={marker} on ch-01")

for i in range(10):
    got = b.query(
        "SELECT count() FROM lecture.events_local WHERE city = 'replica-lab' AND metric = {m:Float64}",
        parameters={"m": float(marker)},
    ).result_rows[0][0]
    print(f"  ch-02 count={got} (try {i+1})")
    if got:
        break
    time.sleep(0.4)

print("ReplicatedMergeTree copies parts. Keeper coordinates the log; it does not store the fact table.")
print("Read ch-02 HTTP from the host as http://localhost:8124 if you are not on the Docker network.")
