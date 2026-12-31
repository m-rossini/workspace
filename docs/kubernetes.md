# Kubernetes deployment conventions

> Hub rule for deploying sibling projects to the home k3s fleet.
> GitOps state lives in [clusters/k8s-fleet/](../clusters/k8s-fleet/).

## Cluster

- Control plane: `perez` (k3s server, WSL). Workers: `tengelmann`, `rossini`, `boyz`, `lilo`.
- Access: IP:NodePort only (no Ingress; `.lan` hostnames need a hosts entry on every machine).
  Storage: `local-path` plus bind mounts per [container-data.md](container-data.md).
- Local registry: `192.168.1.114:5000` (see [container-registry.md](container-registry.md)).

## Commands

| User says | You run |
|---|---|
| "push images" | `make push` in the project (tags `192.168.1.114:5000/<project>/<image>:<sha>`) |
| "deploy app `<name>`" | `kubectl apply -f clusters/k8s-fleet/apps/<name>/` from this hub |
| "check kube" | `kubectl get nodes,pods -A -o wide` |

Manifests always live in `clusters/k8s-fleet/apps/<project>/` (or
`infrastructure/<component>/`), never in the app repos.

## Where does an app run? (node placement)

You only pin a node when something forces it. Otherwise the scheduler decides.

Pin with `nodeSelector` when:

1. **Data gravity** — the app reads/writes a bind directory on that machine
   (`~/container-data-bound/<project>/...` or an existing media/data dir).
2. **Hardware** — needs the big disk/RAM machine (`tengelmann` is 16c/475G).
3. **Owner decision** — the user explicitly asked.

Current placement:

| App | Node | Why |
|---|---|---|
| `fleet-portal` | `lilo` | owner decision |
| `minidlna` | `rossini` | media lives at `/home/rossini/Videos` |
| `international-futebol` | `boyz` | runs there today |
| `onegoodarea` | `tengelmann` | owner decision + biggest hardware |
| `spotdata` | TBD | follow the canonical DB location |
| `registry` | `perez` | control plane |

Stateless apps (portal, nginx) can skip the pin.

## Standard app layout

```
clusters/k8s-fleet/apps/<project>/
├── deployment.yaml   # image from the registry, probes, resources, node pin if needed
├── service.yaml      # ClusterIP unless a node port is required
└── ingress.yaml      # host <app>.lan via Traefik
```

## Insecure registry trust (one-time, needs root per node)

containerd speaks HTTPS by default; the registry is HTTP. On **every** node
(perez, tengelmann, rossini, boyz, lilo):

```bash
sudo mkdir -p /etc/rancher/k3s
sudo tee /etc/rancher/k3s/registries.yaml >/dev/null <<'EOF'
mirrors:
  "192.168.1.114:5000":
    endpoint:
      - "http://192.168.1.114:5000"
EOF
sudo systemctl restart k3s || sudo systemctl restart k3s-agent
```

On perez's Docker Desktop (Windows): Settings → Docker Engine, add
`"insecure-registries": ["192.168.1.114:5000"]`, Apply & Restart.

Symptom when missing: `ImagePullBackOff` with
`http: server gave HTTP response to HTTPS client`.

## Migration recipe (podman/docker → k8s)

1. `make push` the image.
2. Write the manifests under `clusters/k8s-fleet/apps/<project>/`.
3. `kubectl apply -f ...` and verify the pod is Running on the intended node.
4. Stop and disable the old container/quadlet/compose stack.
5. Only then remove its old volumes (named volumes kept per policy).

## Cluster quirks

- **perez (WSL) cannot route pod traffic to/from other nodes.** Verified with
  cross-node pod pings and service curls: the other nodes reach each other,
  perez does not. Consequence: never schedule ingress/single-replica pods
  there. Traefik was moved off perez with a nodeAffinity `NotIn perez` on its
  Deployment (a live change, reapply after k3s upgrades).
- Node firewalls need the k3s ports open: 80/443, 6443, 10250, 8472/udp
  (flannel VXLAN), 30000-32767 (NodePorts); ufw also needs
  `DEFAULT_FORWARD_POLICY="ACCEPT"`.

## Gotchas

- **Service env vars break some images**: k8s injects `MINIDLNA_*`-style vars
  for Services; images that parse env prefixes need `enableServiceLinks: false`.
- **Port collisions**: a k8s pod with `hostNetwork`/`hostPort` fights a
  podman container on the same port (`bind(http): Address in use`) — stop the
  old one first.
- Images are node-local unless pushed to the registry; `imagePullPolicy:
  IfNotPresent` is required for local-only images.
