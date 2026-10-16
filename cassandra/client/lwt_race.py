#!/usr/bin/env python3
"""Two clients race on INSERT ... IF NOT EXISTS.

Exactly one should see [applied]=True. That is Paxos linearizability on one partition,
not a cluster-wide elected leader.
"""
from __future__ import annotations

import threading
import time

from cassandra.cluster import Cluster
from cassandra.query import ConsistencyLevel

CONTACT = ["cassandra-1", "cassandra-2", "cassandra-3"]
EMAIL = "race@example.com"


def try_register(node_index: int, results: dict) -> None:
    # Each thread uses a different contact point so they often pick different coordinators.
    cluster = Cluster([CONTACT[node_index]], protocol_version=5)
    session = cluster.connect("lecture")
    stmt = session.prepare(
        "INSERT INTO lecture.unique_emails (email, username, registered_at) "
        "VALUES (?, ?, toTimestamp(now())) IF NOT EXISTS"
    )
    stmt.consistency_level = ConsistencyLevel.QUORUM
    t0 = time.time()
    row = session.execute(stmt, [EMAIL, f"user-from-{CONTACT[node_index]}"]).one()
    results[CONTACT[node_index]] = {
        "applied": bool(row.applied),
        "elapsed_ms": int((time.time() - t0) * 1000),
        "winner_username": getattr(row, "username", None),
    }
    cluster.shutdown()


def main() -> None:
    setup = Cluster(CONTACT, protocol_version=5)
    session = setup.connect("lecture")
    session.execute("DELETE FROM lecture.unique_emails WHERE email = %s", [EMAIL])
    setup.shutdown()

    results: dict = {}
    threads = [
        threading.Thread(target=try_register, args=(0, results)),
        threading.Thread(target=try_register, args=(1, results)),
    ]
    for t in threads:
        t.start()
    for t in threads:
        t.join()

    print(f"Race on email={EMAIL}")
    applied_true = 0
    for node, info in results.items():
        print(f"  coordinator contact {node}: applied={info['applied']}  {info['elapsed_ms']}ms")
        if info["applied"]:
            applied_true += 1
    print(f"Winners: {applied_true} (must be 1)")
    if applied_true != 1:
        raise SystemExit("Unexpected LWT result — check that all 3 nodes are UN.")


if __name__ == "__main__":
    main()
