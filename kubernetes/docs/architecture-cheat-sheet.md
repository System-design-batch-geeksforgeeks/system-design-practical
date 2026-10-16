# Kubernetes architecture cheat sheet

```text
kubectl apply  --> API server --> etcd (inside kind CP)
                     |
                  controllers (Deployment/RS)
                     |
                  scheduler --> worker kubelets --> pods
                     |
                  Service (ClusterIP / NodePort 30080)
```

```mermaid
flowchart TB
  kubectl[kubectl] --> api[kind_control_plane]
  api --> w1[worker]
  api --> w2[worker2]
  w1 --> pods[web_pods]
  w2 --> pods
  pods --> svc[Service_NodePort]
  svc --> host[localhost_30080]
```
