# 05 — Lecture runbook

## Track A — 60–90 minutes

| Min | What | Doc |
| --- | --- | --- |
| 0–15 | UI, no wizard, seeded job | 01 |
| 15–30 | Controller vs built-in agent | 02 |
| 30–60 | Success, fail, artifact | 03 |
| 60–80 | Open casc.yaml vs UI | 04 |

## Day-before

- [ ] `docker compose build` once so class is not waiting on plugins
- [ ] Trigger a green build

## Break-glass

| Failure | Recovery |
| --- | --- |
| Job missing | Wait; Job DSL runs at boot. `docker logs jenkins --tail 80` |
| 403 on trigger | Crumb; use the scripts, not raw curl |
| Slow boot | RAM; first plugin install |
