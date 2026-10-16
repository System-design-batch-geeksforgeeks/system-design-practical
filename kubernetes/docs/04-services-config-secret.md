# 04 — Service, ConfigMap, Secret (the API)

## Service

```powershell
kubectl -n lecture get svc web -o yaml
```

`type: NodePort` + `nodePort: 30080`. ClusterIP is stable **inside** the cluster; browsers on Windows use the kind extraPortMapping.

From a debug pod (optional):

```powershell
kubectl -n lecture run curl --rm -it --image=curlimages/curl:8.5.0 -- curl -s http://web.lecture.svc.cluster.local
```

That is ClusterIP DNS — the in-cluster client.

## ConfigMap vs Secret

HTML is a ConfigMap mounted at `/usr/share/nginx/html`. Edit `manifests/01-configmap.yaml`, `.\scripts\apply-demo.ps1`, then **restart pods** (ConfigMap mount can be stale):

```powershell
kubectl -n lecture rollout restart deploy/web
```

Secret `web-secret` is env `DEMO_TOKEN`. `kubectl -n lecture get secret web-secret -o yaml` is **base64, not encryption**. kind stores it on the local API server disk. Say that out loud.

End-user client: browser or `Invoke-WebRequest http://localhost:30080`.
