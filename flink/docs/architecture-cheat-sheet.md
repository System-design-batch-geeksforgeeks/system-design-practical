# Flink architecture cheat sheet

```text
Browser / REST  --> JobManager (schedule, checkpoints coord)
                      |  slots
                 TaskManager-1  TaskManager-2
                      | keyed state + timers
                 checkpoint files on disk
```

```mermaid
flowchart LR
  ui[UI_8081] --> jm[JobManager]
  jm --> tm1[TaskManager1]
  jm --> tm2[TaskManager2]
  tm1 --> cp[checkpoints_dir]
  tm2 --> cp
```
