# Container data policy — where persistent data lives

> Hub rule for every sibling project. Source of truth: this file, linked from
> [AGENTS.md](../AGENTS.md). Applies to Docker Compose and Podman Compose alike.

## The rule

1. **Persistent app data is bind-mounted, never in named volumes.** Databases,
   user content, tool state (e.g. pgAdmin's config) all live under one host
   root: `~/container-data-bound/<project>/<service>/`.
2. **Observability data is the only exception.** Telemetry stores (OpenObserve,
   Prometheus, Grafana, Jaeger) may use named volumes **if** they carry an
   explicit, greppable name: `name: <tool>-<project>`
   (e.g. `openobserve-international-futebol-data`). No bare or auto-generated
   names.
3. **No anonymous volumes for anything that matters.** An anonymous volume is
   build junk that outlives its image and clogs the disk.

## Why

One `du` answers "where is my data"; backups are `tar` over one directory;
nothing hides inside `/var/lib/docker/volumes/<64-hex-hash>`. Named volume
names auto-generate per compose project name, so worktrees and one-off runs
mint duplicates (`ar-1005-operator_refresh-cache`, `*_oo_data`, …).

## How to write it

**No absolute paths in committed files.** Each project's `.env` (gitignored)
sets the root once:

```bash
# .env — never committed
CONTAINER_DATA_ROOT=$HOME/container-data-bound
```

Compose services bind through the variable:

```yaml
volumes:
  - ${CONTAINER_DATA_ROOT}/<project>/<service>:/var/lib/postgresql/data
```

**UID mismatch gotcha** (containers with a fixed user, e.g. pgAdmin runs as
UID 5050): either pin the container user to the dir's owner or pre-chown the
bind dir. Prefer `user:` so the compose file stays self-describing:

```yaml
pgadmin:
  user: "5050:5050"   # matches $CONTAINER_DATA_ROOT/<project>/pgadmin
  volumes:
    - ${CONTAINER_DATA_ROOT}/<project>/pgadmin:/var/lib/pgadmin
```

## Migration recipe (volume → bind)

```bash
mkdir -p "$HOME/container-data-bound/<project>"
docker cp <container>:/var/lib/<data> "$HOME/container-data-bound/<project>/<service>"
# switch the compose entry to the bind, restart, verify, then:
docker volume rm <old-volume>
```

## Cleanup

- Anonymous volumes only: `docker volume prune -f` (Docker ≥ 23 prunes
  anonymous only by default; `--all` would touch named ones — don't).
- Full reclaim (images, build cache, stopped containers; volumes untouched):
  `docker system prune -a -f`.

## Audit status (Dec 2026)

| Project | State | Change needed |
|---|---|---|
| onegoodarea | 3 named volumes: `oga-pgadmin-data`, `refresh-cache`, `local-events-data` (postgres already binds `../data/postgres-17`) | convert all three to binds |
| tiny-world | `worlds` volume (demo postgres) | convert to bind |
| international_futebol_data | data already binds `../international_results` ✓; old `oo_data` volumes are stale leftovers | delete stale `*_oo_data` volumes; any future observability store gets `name: openobserve-international-futebol-data` |
| mroffice | `pgadmin-data` (paperless), `nextcloud_aio_mastercontainer` | convert pgadmin to bind; nextcloud-aio is self-managing — decide when it's actually revived |
| spotdata, photo_pipeline, sysdyn, k8s-fleet | bind mounts only ✓ | none |
