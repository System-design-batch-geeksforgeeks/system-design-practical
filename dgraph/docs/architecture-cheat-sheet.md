# Dgraph architecture cheat sheet

```text
Ratel / pydgraph --> Alpha1 / Alpha2  (data, query)
                         ^
                      Zero (membership, tablets)
```

```mermaid
flowchart LR
  ratel[Ratel] --> a1[alpha1]
  py[pydgraph] --> a1
  a1 --> zero[Zero]
  a2[alpha2] --> zero
```
