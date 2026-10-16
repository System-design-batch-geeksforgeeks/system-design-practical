# Internals in depth — Jenkins

Not a distributed database. The interesting internals are **queue + executors + remoting + disk as source of history**.

## 1. Controller is a JVM with a work queue

`Trigger` → `Queue` (waiting items) → **executor** on a **computer** (built-in node here). Two executors = two concurrent `Jenkinsfile` runs. Queueing is visible if you sleep in a stage.

There is no Raft. HA Jenkins is “shared `JENKINS_HOME` on NFS/cloud” plus a single active controller — a different, painful story. This kit is one controller.

## 2. Pipeline CPS

Declarative `pipeline { }` compiles to a **CpsFlowExecution**. Steps are continuations; the program can resume after a controller restart **if** the run was serialized to `jenkins_home/jobs/.../builds/`. Durable task vs in-memory `echo`.

## 3. JCasC and Job DSL

On boot, Configuration as Code applies `casc.yaml` (users, executors, crumb issuer). Job DSL script creates `lecture-pipeline` from an embedded Jenkinsfile. The UI is a projection. Reload CasC = restart in this kit.

## 4. HTTP API

`/crumbIssuer` CSRF token, then `POST /job/lecture-pipeline/buildWithParameters`. JSON `/api/json` is the machine API. That is what Python/Java walkthroughs call.

## 5. Remoting (unused here)

Port 50000 is the inbound agent protocol. Agents are separate JVMs with executors. We publish the port and do not attach an agent — on purpose (Windows DinD).

## 6. What lives on disk (`JENKINS_HOME`)

```text
jobs/lecture-pipeline/config.xml          # job definition (seeded by Job DSL / CasC)
jobs/lecture-pipeline/builds/<n>/         # one directory per run
  build.xml                               # result, timing, serialized Pipeline state
  log                                     # console text
  archive/artifact.txt                    # archived artifacts
```

A Pipeline resume after controller restart deserializes the CPS continuation from that build directory. If you delete `builds/`, history is gone. That is why this kit bind-mounts `data/jenkins_home`.

## 7. Queue item vs executor vs agent

A `Queue.Item` is not a running build. It waits until an idle executor on a matching label exists. Built-in node label is effectively “the controller.” Two clicks of Build Now with a sleeping stage → one running, one queued (`build-status` shows this if you are fast).
