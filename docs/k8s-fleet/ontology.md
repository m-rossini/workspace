# k8s-fleet — ontology

> The terms this project uses, and how they relate. High level only.

## Core entities

| Term | Meaning |
|---|---|
| **Cluster** | The single k3s cluster spanning the home machines. |
| **Node** | A machine joined to the cluster. Role is either `control-plane` (`perez`) or worker (`tengelmann`, `rossini`, `boyz`, `lilo`). |
| **Pod** | The smallest running unit; always on exactly one node. |
| **Workload** | A controller that owns pods: `Deployment` (stateless or single-replica), `StatefulSet` (stable identity), `DaemonSet` (one per node), `Job` / `CronJob` (batch). |
| **Service** | A stable virtual address in front of pods (`ClusterIP`, `NodePort`, `LoadBalancer`). |
| **Ingress** | A host-based HTTP route handled by Traefik; convention is `<app>.lan`. |
| **Namespace** | Grouping: `kube-system` (cluster infrastructure), `default` (apps), `argocd` (GitOps). |
| **Registry** | The local image store at `perez:5000`. |
| **Image** | A container image. Two classes: **custom** (built from a sibling project, must be pushed to the Registry) and **public** (Docker Hub / GHCR, pulled by nodes directly). |
| **Application** (Argo CD) | A GitOps unit: a Git path + destination cluster/namespace + sync policy. The **root Application** (`k8s-fleet`) watches `clusters/k8s-fleet`. |
| **Manifest** | YAML declaring desired objects, stored in the hub under `clusters/k8s-fleet/`. |
| **Bind mount** | Host directory exposed to a pod; persistent app data lives under `~/container-data-bound/<project>/<service>/`. |
| **Named volume** | Exception only for observability stores, named `<tool>-<project>`. |
| **Port registration** | A host port recorded in `ports.yaml` under the owning project. |

## Relationships

- A **Cluster** contains **Nodes**; a **Node** runs **Pods**; a **Workload** owns **Pods**.
- A **Service** selects **Pods**; an **Ingress** routes to a **Service**.
- An **Application** syncs **Manifests** into the **Cluster**.
- A **Project** builds a **custom Image** and pushes it to the **Registry**; nodes pull from the **Registry**.
- A **Project** owns a **KB** (`docs/<project>/README.md`) and an **Ontology** (this file).
- A **Pod** is placed on a **Node** by the scheduler, or pinned by **Placement**.

## Placement vocabulary

| Term | Meaning |
|---|---|
| **Data gravity** | The app must run where its data already is (e.g. minidlna on rossini). |
| **Hardware pin** | The app needs the biggest machine (tengelmann). |
| **Owner decision** | The human explicitly chose the node (portal on lilo, OneGoodArea on tengelmann). |
| **Unpinned** | Stateless app; the scheduler decides. |

## Lifecycle vocabulary

| Term | Meaning |
|---|---|
| **Migrated** | The k8s workload runs and the old Podman/Docker stack is stopped. |
| **Cutover** | The moment the old stack is stopped after verification. |
| **Quadlet** | A systemd user unit generated from a `.container` file (the old way minidlna ran). |
| **App-of-apps** | The pattern where one Argo Application manages the others through Git. |

## Health vocabulary

- **Synced**: live state matches Git.
- **Healthy**: the workload's pods are ready.
- **Insecure registry**: an HTTP registry the nodes must be configured to trust.
- **Node isolation**: `perez` can reach the cluster API but not other nodes' pod network.
