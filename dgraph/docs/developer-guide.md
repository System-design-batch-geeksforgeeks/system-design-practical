# Developer guide — Dgraph (perspective 3)

Apps speak **DQL** (gRPC) or **GraphQL** (HTTP). Python: `pydgraph`. Java: `dgraph4j`.

Docker gRPC: `alpha1:9080`. Host HTTP: `localhost:8080` (`/query`, `/mutate`, `/alter`).

## What you get

| Call | Result |
| --- | --- |
| `alter` schema | predicates/indexes |
| RDF `set` mutate `commitNow` | UIDs assigned (`_:alice` → `0x…`) |
| DQL query | JSON graph |
| upsert block | one UID for `eq(email)` |

## Walkthroughs

```powershell
.\scripts\run-client.ps1 -Demo fof
.\scripts\run-client.ps1 -Demo upsert
.\scripts\run-client.ps1 -Demo query
.\scripts\run-client.ps1 -Demo query -Lang java
```

## Minimal Java (dgraph4j)

```java
DgraphClient client = new DgraphClient(DgraphGrpc.newStub(ManagedChannelBuilder.forAddress("alpha1", 9080).usePlaintext().build()));
Response resp = client.newReadOnlyTransaction().query("{ alice(func: eq(name, \"Alice\")) { name follows { name } } }");
System.out.println(resp.getJson().toStringUtf8());
```

Ratel is the interactive client for class.
