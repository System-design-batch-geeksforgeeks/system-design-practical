"""Friends-of-friends traversal. Graph query, not a SQL JOIN lecture."""
import json

import pydgraph

client = pydgraph.DgraphClient(pydgraph.DgraphClientStub("alpha1:9080"))
txn = client.txn(read_only=True)
try:
    res = txn.query(
        """
        query {
          alice(func: eq(name, "Alice")) {
            name
            follows {
              name
              follows {
                name
              }
            }
          }
        }
        """
    )
    print(json.dumps(json.loads(res.json), indent=2))
finally:
    txn.discard()
print("Alice -> (Bob, Carol) -> Dave is a traversal of follows, not a table join.")
