# Internals in depth — Kubernetes

Reconciliation, not SSH. kind is kubeadm-in-Docker; the APIs are real.

## 1. Control plane

- **kube-apiserver:** HTTPS JSON/protobuf. All state changes go through here.
- **etcd:** MVCC key-value (`/registry/pods/...`). Watch = revision stream. kind etcd is inside the control-plane container.
- **kube-scheduler:** binds a Pod to a Node (predicates: resources, taints/tolerations, affinity). Writes `spec.nodeName`.
- **controller-manager:** Deployment → ReplicaSet → Pods; Node controller; EndpointSlice, etc. Each is a **reconcile loop**: read desired, read actual, diff, write.

## 2. Data structures you actually edit

- **Pod spec:** containers, probes, volumes. Ephemeral. UID changes on recreate.
- **ReplicaSet:** selector + replicas count. Owns Pods via labels + ownerRef.
- **Deployment:** rolling update strategy (`maxUnavailable`, `maxSurge`), revision history.
- **Service:** ClusterIP (virtual IP + kube-proxy / iptables/ipvs) or NodePort. Endpoints from ready pods.
- **ConfigMap / Secret:** projected as files or env. Secret is base64 in etcd, **not encryption at rest** in kind.

## 3. Kubelet and runtime

Worker: kubelet watches the API for pods scheduled here, talks to **containerd** (in kind). Readiness probe false → not in Service. liveness → restart.

## 4. Client-go informers (developer-adjacent)

Controllers use **List+Watch**, a local cache, and a workqueue. `kubectl apply` is a three-way merge patch vs last-applied annotation. That is the app-facing API: desired state documents.

## 5. kind specifics

Each “node” is a Docker container. extraPortMappings on the control-plane forwards host 30080 → NodePort. Not multi-AZ, not a real CNI overlay across buildings.

## 6. etcd MVCC and watches

Keys like `/registry/pods/lecture/web-x`. Each write gets a **revision**. `Watch` is “send me events after revision N.” Controllers never poll-scan the whole cluster if they can help it: List once, then Watch. ResourceVersion on objects is that etcd revision (opaque to you).

A **lease** (kubelet node heartbeat, leader election for some controllers) expires → keys attached to the lease can vanish. kind still uses this; the timeout is just small.

## 7. kube-proxy and Service datapath

Service ClusterIP is **not** a pod. kube-proxy programs iptables or ipvs: DNAT ClusterIP:port → a ready EndpointSlice address. NodePort adds a host port on every node. kind extraPortMappings forwards the Docker host into the control-plane container’s NodePort.

Ready = passing readinessProbe. Killing a pod removes it from EndpointSlice; TCP connections die; new connections hit remaining pods.

## 8. Rolling update machinery

Deployment creates a **new ReplicaSet** with the new pod template hash. It raises new RS replicas and lowers old RS according to `maxSurge` / `maxUnavailable`. `kubectl rollout undo` points at a previous ReplicaSet. This kit’s image bump is tiny; the objects are real.

## 9. Honest mapping

kind is one Docker host. You can prove scheduler, ReplicaSet self-heal, rolling update, and Service identity. You cannot prove multi-AZ etcd, cloud LBs, or NetworkPolicy at datacenter scale.
