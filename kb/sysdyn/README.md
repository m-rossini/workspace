# SysDyn knowledge base

SysDyn is a system dynamics (SD) workbench: a DOM-free TypeScript engine that
parses feedback models written as YAML/JSON, simulates them over time, lays them
out as stock-and-flow diagrams, and runs Monte Carlo experiments over a model;
a browser workspace for building and exploring a model library; and a headless
CLI for running plans and exporting outcomes. It is developed and operated
container-only through the project's Make targets.

The [SysDyn ontology](ontology.md) explains how models, simulations, plans and
outcomes relate to one another.

## Objectives

- **Make feedback models tangible.** Edit a model as readable YAML, run it, and
  see stocks, flows, a diagram and a time series react immediately.
- **Turn a model into an experiment.** A plan draws uncertain inputs from
  distributions, runs the model many times, records scalar outputs and tests
  thresholds, so "what might happen" gets a distribution instead of one number.
- **Keep everything local and reproducible.** Models and plans are plain files;
  outcomes are seeded and columnar, ready for pandas, sklearn or an LLM prompt.
- **Stay usable without a backend.** The web app stores the library in
  `localStorage` behind a `ModelStore` interface, so a server store can replace
  it later without touching the views.

## High-level design

| Question | Responsibility |
| --- | --- |
| What is the model? | **`@sysdyn/core` config layer**: parse and validate YAML/JSON into stocks, flows, auxiliaries and parameters, with math.js equations and concept help metadata. |
| What happens over time? | **The engine** orders equations by dependency and integrates them (Euler or RK4), using SD primitives such as `delay`, `smooth`, `pulse`, `step`, `ramp`, `trend` and `rand`. |
| What might happen? | **Plans + Monte Carlo**: sample inputs from distributions with a seeded RNG, run N times, reduce outputs over time windows, test boolean thresholds. |
| What did happen? | **Outcome files**: columnar JSON (one array per input/output/threshold, indexed by run) and flat CSV, plus pass rates per threshold. |
| How do I edit and explore it? | **`@sysdyn/demo`**: a Vite web app with a model library, a workspace dashboard (playback, KPIs, auto-laid-out diagram, time series) and an editor (YAML, guided builder, import/export). |
| How do I automate it? | **`@sysdyn/cli`**: `sysdyn run <plan>` and `sysdyn to-csv <outcome>`; an MCP server exposing the web app's operations is planned (GitHub issue #5). |

## Repository layout

| Path | Role |
| --- | --- |
| `packages/sysdyn-core` | DOM-free TypeScript library: types, concepts, math/expressions, RNG, distributions, primitives, analysis, engine, layout, IO, plans, Monte Carlo, outcomes. |
| `packages/sysdyn-demo` | Standalone web app (Vite + vanilla TS + Chart.js): library, workspace, store, UI. |
| `packages/sysdyn-cli` | Headless CLI over core (run a plan, convert an outcome to CSV). |
| `models/` | Canonical model library as human-editable YAML (`inventory`, the `hp-teams` ladder and frozen versions). Seeded into the web app on first run. |
| `plans/` | Example Monte Carlo plans (e.g. `hp-teams-sweep.yaml`). |
| `outcomes/` | Generated run results (git-ignored); commit plans, not results. |
| `Makefile` + `mk/*.mk` | Container-only interface: build, test, CLI, demo, compose, cleanup. |

## Running it

Everything executes in the dev container (`sysdyn:dev`, Node 22 on Debian slim)
through `make`: `make build`, `make test`, `make test-core`, `make cli
ARGS="run plans/hp-teams-sweep.yaml"`, `make demo`, `make up` / `make down` /
`make logs`, `make shell`, `make push`, `make clean`. Ports come from the hub's
`ports.yaml` (`sysdyn.demo: 5173`).

## Deployment

- Image: `192.168.1.114:5000/sysdyn/sysdyn:<git-sha>` pushed to the local
  registry (`make push`).
- Kubernetes: `workspace` hub manifests `clusters/k8s-fleet/apps/sysdyn/`
  (Deployment + NodePort Service on **30840**), managed by Argo CD.
- Portal: listed in the Fleet Portal as **SysDyn** (tag Simulation), URL
  derived from the Service annotation and NodePort.

## Current scope and roadmap

The shipped product is the engine + library + web workspace + Monte Carlo CLI.
The `hp-teams` model roadmap grows one version at a time (v1 parameters, v2 WIP
buffer + formal learning, v3 technical debt, v4 the people release: staff,
trust, cohesion) and publishes each finished version as a frozen library copy.
The main product backlog is the planned MCP server (issue #5).

## References

- Source: [m-rossini/sysdyn](https://github.com/m-rossini/sysdyn)
- Project README and model roadmap: `README.md`, `ROADMAP.md` in the repo.
- Hub deployment docs: [docs/kubernetes.md](../../docs/kubernetes.md),
  [docs/container-registry.md](../../docs/container-registry.md).
