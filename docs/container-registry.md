# Container registry — custom images

> Hub rule for every sibling project whose images run on k3s (or may run on it).
> Source of truth: this file, linked from [AGENTS.md](../AGENTS.md).

## Registry endpoint

Local registry runs on the k3s control plane:

```
192.168.1.114:5000/<project>/:<git-sha>
```

Port `k8s-fleet → registry: 5000` is registered in [ports.yaml](ports.yaml).
k3s nodes trust `192.168.1.114:5000` as an insecure (HTTP) registry via
`/etc/rancher/k3s/registries.yaml` — no Docker Hub mirroring, no auth, LAN-only.

## Rule

- **Custom-built images** (built from a `Containerfile`/`Dockerfile` in a sibling
  project) **must** be stored into the registry before they can run on k3s:
  `make build` tags `192.168.1.114:5000/<project>/:<sha>`,
  `make push` pushes it.
- **Public images** (`postgres:17`, `nginx:alpine`, `redis:7`,
  `ghcr.io/paperless-ngx/...`, `dpage/pgadmin4:9`, …) stay on Docker Hub/GHCR;
  each k3s node pulls them directly. They never pass through the local registry.
- Tag convention: git short SHA (immutable), never `:latest` in manifests.

## Projects with custom images

| Project | Image(s) built | Registry image(s) | Push scope |
|---|---|---|---|
| `k8s-fleet` | `k8s-fleet-portal:latest` | `192.168.1.114:5000/k8s-fleet/portal` | portal image |
| `spotdata` | `spotdata:latest` | `192.168.1.114:5000/spotdata/spotdata` | web + updater (same image) |
| `international_futebol_data` | `international-futebol-data:prod`, `futebol-web:prod` | `192.168.1.114:5000/international_futebol_data/api`, `192.168.1.114:5000/international_futebol_data/web` | api+mcp share api image |
| `tiny-world` | `tiny-world:dev`, demo image | `192.168.1.114:5000/tiny-world/web`, `192.168.1.114:5000/tiny-world/demo` | coordinate with Codex |
| `OneGoodArea` | `onegoodarea/postgres:local`, `onegoodarea/neon-compat-proxy:local`, `onegoodarea/api:local`, `onegoodarea/api-refresh:local`, `onegoodarea/api-amenities-refresh:local`, `onegoodarea/web:local`, `onegoodarea/local-events:local`, `onegoodarea/stripe-request-proxy:local` | `192.168.1.114:5000/onegoodarea/<service>` | deployable stack images only |
| `photo_pipeline` | `photo-pipeline:<VERSION>` | `192.168.1.114:5000/photo_pipeline/photo-pipeline` | via `scripts/build.sh` + push |
| `sysdyn` | `sysdyn:dev` | `192.168.1.114:5000/sysdyn/sysdyn` | demo image |
| `bns` | `bean-world:latest` | `192.168.1.114:5000/bns/bean-world` | |
| `hextide` | `hextide:dev` | `192.168.1.114:5000/hextide/hextide` | |

### Not pushing (correctly)

| Project | Reason |
|---|---|
| `mroffice` | Public images only — no custom image to push |
| `toejam_and_earl` | No container image |
| `OneGoodArea` test/dev images (`*-test`, `writer-lock-test`, `workspace-check`, `stripe-mock-test`, `api-dev`, `web-dev`) | Not for k8s; keep local only |

### How to push

From each project:

```bash
make build   # builds and tags registry image
make push    # pushes to 192.168.1.114:5000/<project>/:<sha>
```

Push targets are safe to run before migration — they only touch the registry,
they don't change running containers. `:latest`/`:dev` local tags keep working
for existing compose/podman workflows.
