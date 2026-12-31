# Canonical Make targets — workspace hub reference

This document lists the make targets found across the sibling projects and
proposes a single canonical target set to apply in new projects (and to
refactor existing ones toward, **not now — refactoring is explicitly deferred**).

Source of truth for the scan: every sibling directory at the same level as
this repo that ships a `Makefile` / `makefile` / `GNUmakefile`. Read directly
from each sibling's Makefile (no refactor performed).

## 1. Sibling Makefile inventory

| Sibling | Has Makefile? | Notes |
|---|---|---|
| `bns` | yes | Python venv + podman/docker container targets; full local + container test matrix |
| `document_repo` | yes | Paperless-ngx-style compose stack; local + `remote-*` twin targets over SSH |
| `hextide` | yes | JS game; test/lint/image/shell/hotseat/lab-combat/web |
| `international_futebol_data` | yes | Modular `mk/*.mk` includes; local/api/web/dev/prod/provision/versioning. Split-by-functionality reference |
| `mroffice` | yes | Thin entry point; verbs delegated to `make/*.mk` (runtime, nextcloud, paperless, ops, integration) |
| `onegoodarea` | yes | Root `Makefile` includes `build/*.mk`; container stack + app + proof/operator/scripts + test-image targets |
| `photo_pipeline` | yes | Thin wrappers over `scripts/*.sh`; build/verify/test/coverage/run/reconcile/package/shell |
| `sysdyn` | yes | Container-only; build/test/*/cli/demo/up/down/logs/shell/clean |
| `toejam_and_earl` | yes | Godot game; run/editor/test/check/import/smoke/audio/export-*/scores/clean/doctor |
| international_results | no | |
| spotdata | yes | Single `Makefile`, `.DEFAULT_GOAL := help`; `##@` sectioned help with cyan commands and white descriptions. Help-format reference |
| wifi | no | |
| video_pipeline | no | |
| simple_radar | no | |
| health_fitness | no | |
| the_book | no | |
| oracle-oci | no | |
| workspace | yes | Hub `Makefile`, `.DEFAULT_GOAL := help` |
| balance | yes | git init + GitHub repo via GitHub MCP (gh not installed) |
| config | yes | git init + GitHub repo via GitHub MCP (gh not installed) |
| containers | yes | git init + GitHub repo via GitHub MCP (gh not installed) |
| data | no | 30 GB — large dir, reported never auto-initialized (scan-new-projects.sh rule 3) |
| f1_timing | yes | git init + GitHub repo via GitHub MCP (gh not installed) |
| genealogy | yes | git init + GitHub repo via GitHub MCP (gh not installed) |
| tv | no | in `.sync-ignore` ("decided local-only"), 1.7 GB |

## 2. Every target found (grouped by project)

### bns (`Makefile`, `.DEFAULT_GOAL` unset → `all`)
`all`, `check-env`, `venv`, `install`, `run-local`, `run-headless`, `verify`, `test-pytest`, `test-cov`, `test`, `build`, `run`, `run-container`, `run-container-ui`, `logs`, `logs-files`, `logs-latest`, `saves`, `status`, `stop`, `clean`, `help`

### document_repo (`Makefile`, `.DEFAULT_GOAL := help`)
`help`, `init`, `up`, `down`, `restart`, `status`, `logs`, `logs-web`, `admin`, `consume`, `backup`, `pull`, `shell`
Remote twins: `remote-init`, `remote-deploy`, `remote-up`, `remote-down`, `remote-restart`, `remote-status`, `remote-logs`, `remote-logs-web`, `remote-admin`, `remote-consume`, `remote-backup`, `remote-pull`, `remote-shell`

### hextide (`Makefile`, `.DEFAULT_GOAL := help`)
`help`, `test`, `lint`, `image`, `shell`, `clean`, `hotseat`, `lab-combat`, `web`, `web-stop`

### international_futebol_data (`Makefile`, `mk/*.mk` includes, `.DEFAULT_GOAL` unset)
`help`, `local-up`, `local-down`, `local-test`, `local-test-cov`, `install-hooks`
Plus module targets: `api-build/up/down/run/shell/logs/test/test-cov/mcp`, `web-flags/build/up/down/run/shell/logs/test/test-cov`, `build/save`, `dev-build/save/publish/release/deploy/down/provision`, `prod-*` (same + `prod-certbot-init/renew`), `bump-patch/minor/major`, `commit`

### onegoodarea (`Makefile` includes `build/*.mk`, `.DEFAULT_GOAL := help`)
`help`, `stack-engine-info`
`stack-up-min`, `stack-down-min`, `stack-up-full`, `stack-down-full`, `stack-up-db`, `stack-down`, `stack-logs`, `stack-clean`, `build-api-image`, `build-web-image`, `build-apps`, `signal-refresh-build`, `signal-refresh`, `amenities-refresh-build`, `amenities-refresh`, `load-geo`, `stack-dev-up`, `stack-dev-down`, `stack-dev-logs`
`app-setup`, `app-build`, `app-dev`, `app-test`, `app-typecheck`, `app-lint`, `lockfile-refresh`
`pr-proof`, `pr-proof-check`, `pr-proof-test`, `hooks`, `hooks-check`
`refresh-steps-test`, `operator-source`, `operator-spine-reload`, `operator-spine-overlay`, `operator-place-registry`, `operator-peers-rebuild`, `operator-peers-batches`, `operator-normalize-rebuild`, `operator-references-rebuild`, `ci-gate-test`, `deploy-now`, `api-tests-test`, `scripts-test`, `scripts-bootstrap-test-key`, `seed-showcase-key`, `seed-area-pages-key`, `scripts-showcase-seed`, `scripts-run`, `scripts-api-test-suite`
`prepare-test-artifacts`, `api-test-container`, `api-test-coverage-container`, `web-test-container`, `web-test-coverage-container`, `proxy-test-container`, `mcp-test-container`, `writer-lock-test-container`, `source-refresh-test-container`, `operator-loader-test-container`, `operator-loader-db-test-container`, `build-api-test-image`, `build-web-test-image`, `build-stripe-mock-test-image`, `build-workspace-check-image`, `build-test-images`, `test-all-container`

### mroffice (`Makefile`, `make/*.mk` includes, `.DEFAULT_GOAL := help`)
`help`, `doctor`, `init`, `config`, `up`, `down`, `restart`, `ps`, `status`, `storage`, `logs`, `consume`, `admin`, `shell`, `ai-up`, `pull`, `update`, `backup`, `restore`, `smoke`, `test`, `lint`, `deploy`, `paperless-check`, `integration-check`, `clean`, `dev`

### photo_pipeline (`Makefile`, `.DEFAULT_GOAL` unset)
`build`, `verify`, `test`, `coverage`, `run`, `reconcile`, `package`, `shell`, `help`

### sysdyn (`Makefile`, `.DEFAULT_GOAL` unset)
`help`, `build`, `test`, `test-core`, `build-core`, `build-cli`, `cli`, `demo`, `demo-image`, `up`, `down`, `logs`, `shell`, `clean`
Guards: `check-runtime`, `check-compose`

### toejam_and_earl (`Makefile`, `.DEFAULT_GOAL := help`)
`help`, `run`, `editor`, `test`, `check`, `import`, `smoke`, `audio`, `audio-info`, `export-linux`, `export-windows`, `export-all`, `export`, `scores`, `reset-scores`, `clean`, `distclean`, `doctor`

## 3. Canonical target set (recommended for new projects)

Each canonical name below maps to one consistent purpose. Projects may keep
project-specific extras (e.g. `export-windows` for Godot, `remote-*` for
document_repo) in addition to the canonical core.

| Category | Canonical target | Purpose | Projects using a variant |
|---|---|---|---|
| Discovery | `help` | List targets + current variable values | all 8 |
| Discovery | `doctor` / `check-env` / `check-runtime` / `check-compose` | Print environment/tooling diagnostics | bns(check-env), sysdyn(check-runtime/check-compose), mroffice(doctor), toejam_and_earl(doctor) |
| Setup | `init` | Create data dirs + env file from template | document_repo, mroffice |
| Setup | `venv` | Create Python virtualenv | bns |
| Setup | `install` | Install dependencies (from venv stamp) | bns |
| Setup | `install-hooks` | Install git/commit hooks | international_futebol_data |
| Build | `build` | Build container/image | bns, hextide(image), photo_pipeline, sysdyn, international_futebol_data |
| Build | `push` | Push built image to `192.168.1.114:5000/<project>/` | k8s-fleet, spotdata, bns, hextide, sysdyn, tiny-world, photo_pipeline, OneGoodArea |
| Build | `build-core` / `build-cli` | Build language packages | sysdyn |
| Build | `image` | Build test container | hextide |
| Build | `demo-image` | Run image without bind mounts | sysdyn |
| Build | `export` / `export-linux` / `export-windows` | Build distributable binaries | toejam_and_earl |
| Run | `run` | Default run (local or container) | bns, photo_pipeline, toejam_and_earl |
| Run | `run-local` | Run locally (no container) | bns |
| Run | `run-container` / `run-container-ui` | Run detached container (headless / UI) | bns |
| Run | `run-headless` | Bounded headless local run | bns |
| Run | `cli` | Run a CLI with `ARGS="..."` | sysdyn |
| Run | `demo` / `web` / `hotseat` | Interactive foreground server/session | sysdyn(demo), hextide(web/hotseat) |
| Test | `test` | Run test suite (fast) | bns, hextide, photo_pipeline, sysdyn, international_futebol_data(local-test), mroffice |
| Test | `test-pytest` / `test-cov` / `test-core` | Specific test runners | bns, sysdyn |
| Test | `coverage` | Tests with coverage gate | photo_pipeline, bns(test-cov), international_futebol_data(local-test-cov) |
| Test | `verify` | End-to-end foreground verification | bns, photo_pipeline |
| Test | `smoke` | Headless boot + fail on script errors | toejam_and_earl |
| Lint | `lint` | Syntax/secret scan | hextide, mroffice |
| Compose | `up` | Start stack detached | document_repo, sysdyn, international_futebol_data(local-up) |
| Compose | `down` | Stop/remove containers | document_repo, sysdyn, international_futebol_data(local-down) |
| Compose | `restart` | Restart services | document_repo, mroffice |
| Compose | `status` / `ps` | Show service status | bns, document_repo, mroffice(ps/status), sysdyn |
| Compose | `logs` / `logs-web` / `logs-files` / `logs-latest` | Tail logs | bns, document_repo, sysdyn |
| Compose | `shell` | Open shell in container | bns, document_repo, hextide, photo_pipeline, sysdyn, mroffice |
| Compose | `stop` | Stop+remove a named container | bns |
| Compose | `pull` | Pull newest images | document_repo, mroffice |
| Data | `consume` | Copy a file into a consume dir | document_repo, mroffice |
| Data | `saves` / `scores` | List generated artifacts | bns(saves), toejam_and_earl(scores) |
| Backup | `backup` / `restore` | Dump DB + media; restore from backup | document_repo, mroffice |
| Deploy | `deploy` | Deploy to target host | mroffice, international_futebol_data(dev-deploy/prod-deploy) |
| Deploy | `remote-deploy` / `remote-up` / `remote-down` | Remote stack over SSH | document_repo |
| Deploy | `dev-provision` / `prod-provision` | build→save→publish→release→deploy | international_futebol_data |
| Versioning | `bump-patch` / `bump-minor` / `bump-major` | Semver bumps | international_futebol_data |
| Versioning | `commit` | Bump patch + commit | international_futebol_data |
| Cleanup | `clean` | Remove venv/caches/container/image | bns, hextide, photo_pipeline, sysdyn, toejam_and_earl |
| Cleanup | `distclean` | clean + remove caches/builds/packs | toejam_and_earl |
| Cleanup | `reset-scores` | Delete generated score file | toejam_and_earl |

## 4. Canonical Makefile conventions (new projects and refactors)

### Default goal

- Running plain `make` (no target, no arguments) **must** print help. Set
  `.DEFAULT_GOAL := help` explicitly in the root `Makefile`; do not rely on
  `help` merely being the first target.
- `help` must be the documented entry point and should work from the repo root.

### Split by functionality

- Keep the root `Makefile` as a thin entry point: settings, includes, the
  `help` target, and targets that truly span modules (e.g. `local-*`).
- Put the rest in `mk/*.mk` (or `make/*.mk`) split by functional area — one
  file per concern, e.g. `vars.mk`, `api.mk`, `web.mk`, `deploy.mk`,
  `dev.mk`, `prod.mk`, `version.mk`. Include each from the root:
  `include mk/vars.mk`, `include mk/api.mk`, …
- Put shared variables and auto-detection in `vars.mk`; avoid duplicating
  variables across modules.
- Use `international_futebol_data` (`mk/*.mk`) as the split-by-functionality
  reference, and `mroffice` (`make/*.mk`) as another example.
- Every target must still be declared in `.PHONY` somewhere in the included
  makefiles.

### Help format

- Each module and the root use the same `##@ Section` headings and
  `## description` target comments. `help` reads `$(MAKEFILE_LIST)` so
  included modules are listed automatically, grouped in the same functional
  order as the includes.
- Use `spotdata`'s `help` target as the canonical pattern: section headings
  bold, **commands blue/cyan (`\033[36m`)**, descriptions white (default
  terminal colour, reset with `\033[0m`), and current variable values printed
  below the target list.

```make
.DEFAULT_GOAL := help

##@ Setup

init: ## create .env from .env.example if missing
	cp .env.example .env

help: ## list targets and current settings
	@awk 'BEGIN{FS=":.*?## "} /^##@ /{printf "\n\033[1m%s\033[0m\n", substr($$0, 5)} /^[a-z][a-z-]*:.*?## /{printf "  \033[36m%-10s\033[0m %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "  PYTHON=$(PYTHON)  DB=$(DB)"
```

- The awk rule `^[a-z][a-z-]*:.*?## ` matches target names and their `##`
  descriptions; keep descriptions on the target line, with two spaces before
  `##` per Make convention.
- Variables are overridable with `?=` and documented in `help`
  (`VAR=$(VAR)`).
- Container runtime is auto-detected (podman first, then docker), overridable
  via `CONTAINER_RUNTIME=...` — consistent with the permissions work
  (`docker`, `podman` allowed without asking).
- Registry variables: `REGISTRY ?= 192.168.1.114:5000` and
  `TAG ?= $(shell git rev-parse --short HEAD 2>/dev/null || echo latest)`;
  images are tagged `(REGISTRY)/<project>/<name>:$(TAG)` and pushed with
  `make push`. Public images (Docker Hub / GHCR) are not pushed here.
- Thin wrappers delegate to `scripts/*.sh` (photo_pipeline) or included
  `mk/*.mk` / `make/*.mk` modules rather than inlining long recipes.
- **GitHub repo creation / push:** the `gh` CLI is not installed on this
  machine. Per the MCP-first rule in AGENTS.md, use the GitHub MCP server
  (`mcp/servers.json` → `github`) for any GitHub write actions (create repo,
  push, PR) rather than the `gh` CLI.

## 5. Recommended canonical core for a new project

```
help        # list targets
doctor      # environment diagnostics
init        # create dirs + env from template
install     # install dependencies
build       # build image/package
run         # default run
test        # run test suite
coverage    # tests with coverage
up          # compose up -d
down        # compose down
status      # compose ps
logs        # compose logs -f
shell       # shell in container
pull        # pull images
backup      # dump db + media
clean       # remove artifacts
```

Refactoring existing sibling Makefiles to this canonical set is a separate
change; new projects must follow it from the start.
