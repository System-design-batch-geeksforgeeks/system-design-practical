# Dgraph lecture kit

Parent index: [../README.md](../README.md). Run commands from **this `dgraph/` directory**.

Zero + two Alphas + Ratel. Predicates are the shard unit. Replication factor is **1** in this kit (honest: kill an Alpha and some tablets are unavailable). Three Alphas with `--replicas=3` is production HA — we do not pretend two nodes are RF=3.

## Three perspectives

1. **Internals** — posting lists, tablets, Zero vs Alpha, MVCC: [docs/internals-in-depth.md](docs/internals-in-depth.md)
2. **Infra** — compose, Ratel, kill Alpha: labs 01–03 and [docs/infra-playbook.md](docs/infra-playbook.md)
3. **Developer** — DQL/gRPC Python + Java: [docs/developer-guide.md](docs/developer-guide.md)

## What you can prove live vs what you only explain

| Topic | Live evidence | Honest limit |
| --- | --- | --- |
| Zero vs Alpha | `zero:6080/state`, two alpha containers | One kernel |
| Tablets / predicates | `/state` JSON groups | RF=1 |
| Kill Alpha | Queries that hit that group fail | Not multi-AZ |
| DQL traversal | friends-of-friends Python | Tiny graph |
| Upsert | same email → one uid | Not Cassandra LWT |
| Ratel | http://localhost:8000 | Browser on the host |

## Hardware

Docker **~2 GB**. Ratel 8000, Alpha 8080, Alpha2 8083, Zero 5080/6080, gRPC 9080/9081.

## Quick start

```powershell
cd dgraph
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\cluster-up.ps1
.\scripts\load-schema.ps1
.\scripts\run-client.ps1 -Demo fof
```

```bash
chmod +x scripts/*.sh
./scripts/cluster-up.sh
./scripts/load-schema.sh
```

## Lecture path

1. [docs/00-windows-prerequisites.md](docs/00-windows-prerequisites.md)
2. [docs/01-zero-and-alphas.md](docs/01-zero-and-alphas.md)
3. [docs/02-schema-and-seed.md](docs/02-schema-and-seed.md)
4. [docs/03-tablets-and-alpha-failure.md](docs/03-tablets-and-alpha-failure.md)
5. [docs/04-client-dql-graphql.md](docs/04-client-dql-graphql.md)
6. [docs/developer-guide.md](docs/developer-guide.md)
7. [docs/internals-in-depth.md](docs/internals-in-depth.md)
8. [docs/infra-playbook.md](docs/infra-playbook.md)
9. [docs/05-lecture-runbook.md](docs/05-lecture-runbook.md)
10. [docs/architecture-cheat-sheet.md](docs/architecture-cheat-sheet.md)
11. [docs/command-index.md](docs/command-index.md)

## Teaching correction

**Not a relational JOIN engine.** `follows { follows { name } }` is a graph traversal. Tablets (predicates) are what Zero places on Alphas.

## Repo map

```
docker-compose.yml    zero, alpha1, alpha2, ratel
schema/               DQL schema + RDF seed
client/               pydgraph fof + upsert + query_walkthrough
client/java/          dgraph4j QueryWalkthrough
data/                 zw / w (gitignored)
```
