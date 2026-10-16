# Developer guide — Jenkins (perspective 3)

Two APIs: the **Jenkinsfile** (what the build *is*) and the **REST API** (how another app starts/watches builds).

## Jenkinsfile contract

Stages `Build` → `Test` → `Flaky` → `Archive`. Parameter `FAIL_FLAKY`. Artifact `artifact.txt`. Copy: [`Jenkinsfile`](../Jenkinsfile).

## HTTP walkthroughs

From the host (scripts already do crumbs):

```powershell
.\scripts\trigger-build.ps1
.\scripts\build-status.ps1
.\scripts\run-client.ps1 -Demo api
.\scripts\run-client.ps1 -Demo api -Lang java
```

What you get: HTTP 201 on queue, then `lastBuild.result` = `SUCCESS` / `FAILURE`, `building` boolean, console text at `/lastBuild/consoleText`.

## Minimal Java

```java
HttpRequest crumb = HttpRequest.newBuilder(URI.create("http://jenkins:8080/crumbIssuer/api/json")).header("Authorization", basic).build();
// POST /job/lecture-pipeline/buildWithParameters?FAIL_FLAKY=false with Jenkins-Crumb header
```

## Pitfalls

- CSRF crumb required unless disabled.
- The UI is not SCM. Change the Jenkinsfile/CasC, not only the job config screen.
- `agent any` here is the controller. In production, `agent { label 'linux' }`.
