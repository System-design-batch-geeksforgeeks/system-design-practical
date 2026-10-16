# 05 — Lecture runbook

## Track A — 90 minutes

| Min | What | Doc |
| --- | --- | --- |
| 0–15 | Zero/Alpha, Ratel | 01 |
| 15–35 | Schema, seed, reverse edge | 02 |
| 35–60 | /state, kill alphas, RF=1 honesty | 03 |
| 60–90 | fof + upsert clients | 04 |

## Day-before

- [ ] Pull dgraph, ratel, curl, python
- [ ] `cluster-up` + `load-schema` + Ratel query once

## Break-glass

| Failure | Recovery |
| --- | --- |
| Alpha unhealthy | `docker logs dgraph-zero --tail 40` |
| whitelist errors | compose already sets `--security whitelist=0.0.0.0/0` |
| empty fof | `load-schema` again |
