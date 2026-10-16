"""CRUD walkthrough: INSERT + SELECT + execution info (coordinator)."""
from cassandra.cluster import Cluster
from cassandra.policies import DCAwareRoundRobinPolicy, TokenAwarePolicy
from cassandra.query import ConsistencyLevel, SimpleStatement

cluster = Cluster(
    ["cassandra-1", "cassandra-2", "cassandra-3"],
    load_balancing_policy=TokenAwarePolicy(DCAwareRoundRobinPolicy(local_dc="dc1")),
    protocol_version=5,
)
session = cluster.connect("lecture")
ins = SimpleStatement(
    "INSERT INTO lecture.users (username, email, full_name, city) VALUES (%s,%s,%s,%s)",
    consistency_level=ConsistencyLevel.QUORUM,
)
session.execute(ins, ("dev-alice", "dev@lecture.local", "Dev Alice", "delhi"))
sel = SimpleStatement(
    "SELECT username, city FROM lecture.users WHERE username = %s",
    consistency_level=ConsistencyLevel.QUORUM,
)
rs = session.execute(sel, ("dev-alice",))
row = rs.one()
print("row:", dict(row) if row else None)
print("coordinator:", rs.response_future.coordinator_host)
print("queried CL=QUORUM. Token-aware policy prefers a replica as coordinator.")
cluster.shutdown()
