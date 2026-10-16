# 02 — Schema and seed graph

```powershell
.\scripts\load-schema.ps1
```

`name`, `email` (upsert index), `follows` with `@reverse` so `~follows` is incoming.

In Ratel, run:

```
{
  alice(func: eq(name, "Alice")) {
    name
    follows { name }
    ~follows { name }
  }
}
```

Alice follows Bob and Carol. Nobody follows Alice in the seed, so `~follows` is empty for her. Dave is followed by Bob and Carol.
