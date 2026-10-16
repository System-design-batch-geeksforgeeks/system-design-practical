# 02 — Controller vs agent

This container **is** the controller. **Built-in node** has 2 executors (`numExecutors: 2` in CasC). Builds run *on the controller process* — fine for lecture, a footgun in production.

Show: **Manage Jenkins → Nodes**. Only `built-in`. Say: remote agents (SSH, Kubernetes clouds, inbound `50000`) are how you isolate work. Port 50000 is published so you can *point at it*, not so we attach an agent today.

Queue demo: `trigger-build` twice quickly; the second waits if both executors are busy (they will not be, on this tiny job — trigger with a sleep if you extend the Jenkinsfile).
