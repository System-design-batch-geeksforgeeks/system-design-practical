# Jenkins architecture cheat sheet

```text
Browser / trigger scripts  -->  Controller (this container)
                                   built-in executors run the Jenkinsfile
                                   jenkins_home = history + artifacts
```

```mermaid
flowchart LR
  ui[Browser_8082] --> ctl[Controller]
  scripts[trigger-build] --> ctl
  ctl --> exec[built_in_executors]
  exec --> home[jenkins_home]
```
