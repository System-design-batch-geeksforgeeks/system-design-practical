# Developer guide — Kubernetes (perspective 3)

The application-facing API is **declarative YAML + kubectl** (or a client library that speaks the same REST). End users hit the **Service**. Platform code lists/watches objects.

Clients in this kit run on the **host** (kind kubeconfig lives in `~/.kube`), not inside Compose.

## What you get

| You apply | API server stores | User sees |
| --- | --- | --- |
| Deployment replicas: 3 | RS + 3 Pods | 3 containers |
| Service NodePort 30080 | ClusterIP + node port | http://localhost:30080 HTML from ConfigMap |
| `kubectl delete pod` | Pod gone | New pod (RS) |
| ConfigMap change + rollout | new ReplicaSet/pods | new HTML |

## Walkthroughs

```powershell
.\scripts\run-client.ps1 -Demo pods
.\scripts\run-client.ps1 -Demo pods -Lang java
```

These shell out to `kubectl` so you do not fight Docker Desktop kubeconfig. A production Java service would use `io.fabric8:kubernetes-client` or official `client-java` with in-cluster config.

## Minimal Java (official client sketch)

```java
KubernetesClient client = new KubernetesClientBuilder().build();
client.pods().inNamespace("lecture").list().getItems()
    .forEach(p -> System.out.println(p.getMetadata().getName() + " " + p.getStatus().getPhase()));
```

## YAML is the contract

[`manifests/03-deployment.yaml`](../manifests/03-deployment.yaml) + Service. Apps should not SSH to nodes.
