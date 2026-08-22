#!/usr/bin/env python3
"""Application-side view of partitioning.

Prints Murmur3 token, replica owners, and which node coordinated the query.
Token-aware policy prefers a replica as coordinator; round-robin does not.
"""
from __future__ import annotations

import argparse

from cassandra.cluster import Cluster
from cassandra.metadata import murmur3
from cassandra.policies import DCAwareRoundRobinPolicy, RoundRobinPolicy, TokenAwarePolicy
from cassandra.query import ConsistencyLevel

CONTACT = ["cassandra-1", "cassandra-2", "cassandra-3"]
USERS = ["alice", "bob", "carol", "dave", "eve", "mallory", "trent", "victor"]


def connect(token_aware: bool) -> tuple[Cluster, object]:
    if token_aware:
        lb = TokenAwarePolicy(DCAwareRoundRobinPolicy(local_dc="dc1"))
        label = "TokenAwarePolicy"
    else:
        lb = RoundRobinPolicy()
        label = "RoundRobinPolicy"
    print(f"Load balancing: {label}")
    cluster = Cluster(CONTACT, load_balancing_policy=lb, protocol_version=5)
    session = cluster.connect("lecture")
    return cluster, session


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--round-robin", action="store_true", help="Disable token-aware routing")
    args = parser.parse_args()

    cluster, session = connect(token_aware=not args.round_robin)
    prepared = session.prepare("SELECT username, city FROM lecture.users WHERE username = ?")
    prepared.consistency_level = ConsistencyLevel.QUORUM

    print(f"{'user':<10} {'token':<22} {'replicas':<45} coordinator")
    print("-" * 110)
    for name in USERS:
        bound = prepared.bind((name,))
        replicas = cluster.metadata.get_replicas("lecture", bound.routing_key)
        replica_ips = ",".join(sorted(str(h.address) for h in replicas))
        token = murmur3(bound.routing_key)
        future = session.execute_async(bound)
        row = future.result().one()
        coord = future.coordinator_host
        coord_s = str(coord.address) if coord else "?"
        print(f"{name:<10} {token:<22} {replica_ips:<45} {coord_s}")
        assert row is not None, f"missing row for {name} — run load-schema first"

    cluster.shutdown()


if __name__ == "__main__":
    main()
