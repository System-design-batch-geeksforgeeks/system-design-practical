# 00 — Windows prerequisites

From `dgraph/`. Ports 8000, 8080, 8083, 5080, 9080.

```powershell
docker pull dgraph/dgraph:v24.1.1
docker pull dgraph/ratel:latest
docker pull curlimages/curl:8.5.0
docker pull python:3.12-slim
Set-ExecutionPolicy -Scope Process Bypass
```

Do not run Flink at the same time if you need 8081 vs 8080 mental bandwidth; they do not collide, but RAM does.
