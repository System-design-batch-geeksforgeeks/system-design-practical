# Jenkins lecture kit

Parent index: [../README.md](../README.md). Run commands from **this `jenkins/` directory**.

Jenkins LTS with **Configuration as Code** (no setup wizard). Built-in executors only — **no Docker-in-Docker**. The client contract is the **Jenkinsfile**. Login `admin` / `lecture` (lecture laptop only, never production).

## Three perspectives

1. **Internals** — queue, CPS, JCasC, remoting: [docs/internals-in-depth.md](docs/internals-in-depth.md)
2. **Infra** — controller, jobs on disk: labs 01–04 and [docs/infra-playbook.md](docs/infra-playbook.md)
3. **Developer** — Jenkinsfile + REST Python/Java: [docs/developer-guide.md](docs/developer-guide.md)

## What you can prove live vs what you only explain

| Topic | Live evidence | Honest limit |
| --- | --- | --- |
| Controller vs agent | One container, 2 built-in executors | No remote agents |
| JCasC desired state | `controller/casc.yaml` seeds the job | Restart needed if you edit CasC |
| Pipeline stages | Blue / stage view, console | Tiny pipeline |
| Fail then rerun | `FAIL_FLAKY=true` then false | Not flaky infrastructure |
| Artifacts | `artifact.txt` on the build | Local disk `jenkins_home` |
| Queue | Trigger twice quickly | One executor story |

## Hardware

Docker **~2 GB**. UI **http://localhost:8082** (8080/8081 reserved for Dgraph/Flink).

## Quick start

```powershell
cd jenkins
Set-ExecutionPolicy -Scope Process Bypass
.\scripts\cluster-up.ps1          # first build of the image is slow
.\scripts\trigger-build.ps1
.\scripts\build-status.ps1
```

```bash
chmod +x scripts/*.sh
./scripts/cluster-up.sh
./scripts/trigger-build.sh
```

Fail on purpose: `.\scripts\trigger-build.ps1 -FailFlaky`

## Lecture path

1. [docs/00-windows-prerequisites.md](docs/00-windows-prerequisites.md)
2. [docs/01-controller-up.md](docs/01-controller-up.md)
3. [docs/02-controller-vs-agent.md](docs/02-controller-vs-agent.md)
4. [docs/03-pipeline-fail-rerun.md](docs/03-pipeline-fail-rerun.md)
5. [docs/04-jcasc-source-of-truth.md](docs/04-jcasc-source-of-truth.md)
6. [docs/developer-guide.md](docs/developer-guide.md)
7. [docs/internals-in-depth.md](docs/internals-in-depth.md)
8. [docs/infra-playbook.md](docs/infra-playbook.md)
9. [docs/05-lecture-runbook.md](docs/05-lecture-runbook.md)
10. [docs/architecture-cheat-sheet.md](docs/architecture-cheat-sheet.md)
11. [docs/command-index.md](docs/command-index.md)

## Teaching correction

**The UI is not the source of truth. The Jenkinsfile / JCasC is.** Controller is not an agent. This kit does **not** mount `docker.sock`.

## Repo map

```
controller/Dockerfile     plugins + JCasC baked in
controller/casc.yaml      admin user, seeded pipeline job
Jenkinsfile               readable copy of the pipeline
scripts/                  up, trigger, status, run-client (Python/Java REST)
client/                   api_walkthrough.py
client/java/              HttpClient crumb + buildWithParameters
data/jenkins_home         persistent (gitignored)
```
