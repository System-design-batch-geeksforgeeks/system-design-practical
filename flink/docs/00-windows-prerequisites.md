# 00 — Windows prerequisites

From `flink/`. Docker memory **≥ 3 GB**. Port **8081** free.

```powershell
netstat -ano | findstr "8081"
docker pull flink:1.20.1-java17
Set-ExecutionPolicy -Scope Process Bypass
```
