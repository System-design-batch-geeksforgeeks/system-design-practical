# 03 — Self-heal and rolling update

## Self-heal

```powershell
kubectl -n lecture get pods
kubectl -n lecture delete pod <one-web-pod>
kubectl -n lecture get pods -w
```

ReplicaSet creates a replacement. **You deleted a pod, not the app.** That is reconciliation.

## Rolling update

```powershell
kubectl -n lecture set image deploy/web nginx=nginx:1.27
kubectl -n lecture rollout status deploy/web
kubectl -n lecture rollout history deploy/web
```

(If already on 1.27, change annotation):

```powershell
kubectl -n lecture annotate deploy/web lecture/kick="$(Get-Date -Format o)" --overwrite
```

`maxUnavailable: 0` in the manifest keeps serving during the roll. Show `kubectl describe` Events.
