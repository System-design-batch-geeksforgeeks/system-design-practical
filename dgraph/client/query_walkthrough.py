"""Simple DQL query walkthrough — JSON you get back from Alpha."""
import json
import pydgraph

client = pydgraph.DgraphClient(pydgraph.DgraphClientStub("alpha1:9080"))
txn = client.txn(read_only=True)
try:
    res = txn.query("{ q(func: has(name)) { name email } }")
    print(json.dumps(json.loads(res.json), indent=2))
finally:
    txn.discard()
print("That JSON is the application contract. Traversals are extra nested blocks, not SQL joins.")
