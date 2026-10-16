# 00 — Windows prerequisites

From `jenkins/`. Port **8082** free. First image build downloads plugins — do it on campus Ethernet the night before.

```powershell
netstat -ano | findstr "8082"
docker pull jenkins/jenkins:lts-jdk17
Set-ExecutionPolicy -Scope Process Bypass
```
