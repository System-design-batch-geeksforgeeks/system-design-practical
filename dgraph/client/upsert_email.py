"""Upsert on email: second insert with the same email does not create a duplicate person."""
import json
import uuid

import pydgraph

client = pydgraph.DgraphClient(pydgraph.DgraphClientStub("alpha1:9080"))
email = "erin@lecture.local"
name = f"Erin-{uuid.uuid4().hex[:6]}"

query = """
query q($email: string) {
  q(func: eq(email, $email)) { v as uid }
}
"""
nquad = f"""
uid(v) <name> "{name}" .
uid(v) <email> "{email}" .
"""

for i in range(2):
    txn = client.txn()
    try:
        mut = pydgraph.Mutation(set_nquads=nquad.encode())
        req = pydgraph.Request(
            query=query, mutations=[mut], vars={"$email": email}, commit_now=True
        )
        txn.do_request(req)
        print(f"upsert {i+1} committed as {name}")
    finally:
        txn.discard()

read = client.txn(read_only=True)
try:
    res = read.query(
        """{ q(func: eq(email, "erin@lecture.local")) { uid name email } }"""
    )
    print(json.dumps(json.loads(res.json), indent=2))
finally:
    read.discard()
print("One uid for one email. That is upsert, not Cassandra LWT.")
