#!/usr/bin/env python3
"""Show how often each node is chosen as coordinator.

Token-aware + QUORUM: coordinator is usually a replica that owns the partition.
Round-robin: coordinator rotates; that node then forwards to the real replicas.
"""
from __future__ import annotations

import argparse
from collections import Counter

from cassandra.cluster import Cluster
from cassandra.policies import DCAwareRoundRobinPolicy, RoundRobinPolicy, TokenAwarePolicy
from cassandra.query import ConsistencyLevel

CONTACT = ["cassandra-1", "cassandra-2", "cassandra-3"]


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--round-robin", action="store_true")
    parser.add_argument("--n", type=int, default=24)
    parser.add_argument("--user", default="alice")
    args = parser.parse_args()

    if args.round_robin:
        lb = RoundRobinPolicy()
        print("Policy: RoundRobinPolicy (any node may coordinate)")
    else:
        lb = TokenAwarePolicy(DCAwareRoundRobinPolicy(local_dc="dc1"))
        print("Policy: TokenAwarePolicy (prefer a replica as coordinator)")

    cluster = Cluster(CONTACT, load_balancing_policy=lb, protocol_version=5)
    session = cluster.connect("lecture")
    prepared = session.prepare("SELECT username FROM lecture.users WHERE username = ?")
    prepared.consistency_level = ConsistencyLevel.QUORUM
    bound = prepared.bind((args.user,))
    replicas = {str(h.address) for h in cluster.metadata.get_replicas("lecture", bound.routing_key)}
    print(f"Replicas for '{args.user}': {sorted(replicas)}")

    counts: Counter[str] = Counter()
    for _ in range(args.n):
        future = session.execute_async(bound)
        future.result()
        coord = str(future.coordinator_host.address)
        counts[coord] += 1

    print(f"Coordinator chosen over {args.n} queries:")
    for host, n in sorted(counts.items()):
        mark = "  <-- replica" if host in replicas else "  <-- NOT a replica (must forward)"
        print(f"  {host}: {n}{mark}")
    cluster.shutdown()


if __name__ == "__main__":
    main()
