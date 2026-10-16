# 04 — Client usage (DQL, upsert, GraphQL)

```powershell
.\scripts\run-client.ps1 -Demo fof
.\scripts\run-client.ps1 -Demo upsert
```

`friends_of_friends.py` prints Alice → follows → follows (Dave). That is the application API: **pydgraph** over gRPC `alpha1:9080`.

`upsert_email.py` runs the same email twice; Ratel `{ q(func: eq(email, "erin@lecture.local")) { uid } }` should show **one** uid.

## GraphQL (Ratel / HTTP)

Dgraph can serve GraphQL from a schema posted to `/admin/schema`. For class, stay on DQL unless someone asks. GraphQL is another client surface on the **same** Alphas, not a second database.

Example query conceptually:

```graphql
query {
  queryPerson(filter: { name: { eq: "Alice" } }) {
    name
    follows { name }
  }
}
```

(Requires a GraphQL schema load — skip if you did not alter `/admin/schema`.)
