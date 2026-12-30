# k8s-fleet — knowledge base

> High-level KB for the home Kubernetes fleet project. Low-level runbooks
> live in [docs/kubernetes.md](../kubernetes.md); policy files in
> [docs/container-data.md](../container-data.md) and
> [docs/container-registry.md](../container-registry.md).

## Objective

Run the home services on one Kubernetes cluster instead of a mix of Docker
and Podman hosts, with a single GitOps source of truth and a single deploy UI.

What that buys us:

- one place to see what runs where (Argo CD),
- one way to deploy (push manifests to Git, not hand-run compose),
- one way to build and ship custom images (local registry),
- one storage convention for every project's data.

## High-level architecture

- **Cluster:** k3s. Control plane on `perez` (WSL2 Ubuntu); workers are the
  Linux machines: `tengelmann`, `rossini`, `boyz`, `lilo`.
- **GitOps:** Argo CD runs in the cluster; a root Application watches
  `workspace/clusters/k8s-fleet` and reconciles everything under it.
- **Images:** custom images go to the local registry on `perez:5000`;
  public images come straight from Docker Hub / GHCR.
- **Ingress:** Traefik, one Ingress per app, hostnames of the form
  `<app>.lan`.
- **Storage:** persistent app data is bind-mounted under
  `~/container-data-bound/<project>/<service>/`; only observability stores
  may use named volumes, with explicit `<tool>-<project>` names.
- **Placement:** pods are pinned to a node only when data gravity, hardware,
  or the owner requires it; otherwise the scheduler decides.

## Placement model

| App | Node | Reason |
|---|---|---|
| registry | perez | control plane |
| minidlna | rossini | media lives on rossini |
| fleet-portal | lilo | owner decision |
| international-futebol | boyz | runs there today |
| onegoodarea | tengelmann | owner decision + biggest hardware |
| spotdata | undecided | follows the canonical DB |

Mechanism: `nodeSelector: kubernetes.io/hostname: <node>` for hard pins;
`nodeAffinity` for exclusions (e.g. keeping ingress/DNS off `perez`).

## Known structural constraints

- **`perez` (WSL) cannot route pod traffic to or from other nodes.** The
  Linux workers reach each other fine. Single-replica cluster services
  (Traefik, CoreDNS) must not be scheduled there, or the whole cluster loses
  ingress/DNS. This is why those deployments carry an affinity excluding
  `perez`.
- **Node firewalls must allow the k3s ports** (80/443, 6443, 10250,
  8472/udp flannel VXLAN, 30000-32767 NodePorts); `ufw` also needs
  `DEFAULT_FORWARD_POLICY="ACCEPT"`.
- **The registry is HTTP, not HTTPS**, so every node needs it listed as an
  insecure mirror in `/etc/rancher/k3s/registries.yaml`.

## Delivery lifecycle

1. Build and push the image to the registry (`make push`).
2. Write manifests under `clusters/k8s-fleet/apps/<project>/`.
3. Commit; Argo CD syncs, or `kubectl apply` while bootstrapping.
4. Verify the pod on its intended node.
5. Stop and disable the old Podman/Docker container/quadlet/compose stack.
6. Remove old volumes only after the data has moved.

A project is **migrated** only when step 5 is done.

## Current state (2026-12-30)

- Cluster healthy with 5 nodes; ingress and NodePorts working after the
  firewall fixes (ingress host-based routing works from the LAN; WSL itself
  still cannot curl LAN port 80).
- Registry running on `perez:5000`; one test image pushed.
- Argo CD installed; `argocd.lan` served through Traefik; root Application
  `k8s-fleet` syncing the hub manifests.
- In k8s: `registry`, `minidlna` (quadlet retired), `fleet-portal` (old
  tengelmann:8090 container still running, cutover pending).
- Still on Podman/Docker: futebol (boyz), spotdata + old portal (tengelmann),
  OneGoodArea, mroffice, tiny-world.
- Open work: GitHub issues #2-#11 in `m-rossini/k8s-fleet`.

## Where to look

- Cluster plan and decisions: `k8s-fleet/docs/plan.md` (separate repo).
- Deploy conventions and quirks: [docs/kubernetes.md](../kubernetes.md).
- Manifests: `clusters/k8s-fleet/`.
- Ports: `ports.yaml` (`k8s-fleet` project).
