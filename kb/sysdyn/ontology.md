# SysDyn ontology

This ontology describes the system dynamics concepts covered by the
[SysDyn knowledge base](README.md): how a model is written, how it becomes a
simulation, how a plan turns it into an experiment, and how the web app and the
cluster operate on it.

## What is a model?

| Concept | Relationships |
| --- | --- |
| Model (`SysDynConfig`) | The root of a model document: a `model` block plus an optional `version`. It holds the time settings, parameters, stocks, flows, auxiliaries and concept metadata. |
| Time config | The run window: `start`, `stop`, `dt` and an optional `unit` (week, month, …). Every simulation and plan uses one. |
| Parameter | A constant for one run (a policy lever or assumption). A plan can sample it instead of fixing it. |
| Stock | An accumulation with an initial value and named inflows/outflows. Its value changes only through those flows. |
| Flow | A rate that fills or drains stocks. It has an equation and optional `from`/`to` stocks. |
| Auxiliary | An intermediate equation used to make flows readable; it is evaluated in dependency order. |
| Equation | A math.js expression over other variables and primitives. Unknown names and reference cycles are validation errors. |
| Primitive | A built-in SD function: `delay`, `smooth`, `pulse`, `step`, `ramp`, `rand`, `delay1`, `delay3`, `trend`. |
| Concept | Help metadata (`id`, `name`, `summary`, `whenToUse`, examples, references, math notes) attached to model elements, shown by the `?` icons in the workspace. |

## How does a model become a simulation?

| Concept | Relationships |
| --- | --- |
| Simulation | Integrates the ordered equations over the time config. The integrator is `euler` (default) or `rk4`. |
| Dependency ordering | Sorts auxiliaries and flows so each reads already-computed values; a cycle or unknown variable is reported as a validation issue. |
| Validation issue | An error or warning produced while parsing or validating a config. |
| Simulation result | The config plus a series of `{t, values}`, the variable list and any warnings. |
| Diagram layout | Auto-places stocks, flows, auxiliaries, parameters and clouds as nodes, with flow and influence edges, for the workspace diagram. |

## What is an experiment?

| Concept | Relationships |
| --- | --- |
| Plan | A Monte Carlo experiment that references a library model id (or inlines a model) and declares `runs`, `seed`, optional `time`, `inputs`, `outputs` and `thresholds`. |
| Input | One sampled variable plus a distribution. `kind: parameter` (default) samples a parameter; `kind: initial` samples a stock's initial value. |
| Distribution | `fixed`, `uniform{min,max}`, `normal{mean,std,min?,max?}`, `triangular{min,mode,max}`, `lognormal{mu,sigma}` or `{mean,std}`, `choice{values,weights?}`. |
| Output | A per-run scalar KPI: an `expr` evaluated `at` a time, `end`, or a `{from,to,reduce}` window where `reduce` is `max|min|mean|last|first|integral`. |
| Threshold | A boolean condition over outputs (e.g. `final_delivered >= 325`); the outcome reports its pass rate. |
| Run | One sampled simulation. The seeded RNG makes a plan reproducible: same seed, same outcome file. |
| Outcome | The saved result as columnar JSON (one array per input, output and threshold, indexed by run) or as a flattened CSV. |

## How does the web app relate to a model?

| Concept | Relationships |
| --- | --- |
| Library | The landing view: cards for every stored model, with search, new, import, duplicate, export and delete. |
| Stored model | A library entry: `id`, `title`, description, tags, YAML source, timestamps and a `builtin` flag for seeded models. |
| Model store | The persistence interface (`ModelStore`). `LocalModelStore` writes to `localStorage` under `sysdyn.models.v1`; a backend store can replace it. |
| Workspace | The per-model view with two tabs: Dashboard and Edit. |
| Dashboard | Playback (play/pause, reset, step, speed, scrubber), stock KPI cards, the diagram (tank fill, flow thickness, selectable links) and the time-series chart. |
| Editor | The YAML source (autosaved), Parse & Run, the guided builder, and YAML/JSON export and import. |
| Built-in model | A model seeded from `models/*.yaml` on first run. Seeding never overwrites user edits; dropping a file into `models/` publishes a new library entry. |

## How is SysDyn operated?

| Concept | Relationships |
| --- | --- |
| CLI (`sysdyn`) | `run <plan.yaml>` writes an outcome (`--models`, `--out`, `--runs`, `--seed`, `--integrator` override the plan); `to-csv <outcome.json>` flattens it. |
| Make targets | The container-only interface: `build`, `test`, `test-core`, `build-core`, `build-cli`, `cli`, `demo`, `demo-image`, `up`, `down`, `logs`, `shell`, `push`, `clean`. |
| Image | `sysdyn:dev`, built from the `Containerfile` (Node 22), runnable with or without source bind mounts. |
| Registry image | `192.168.1.114:5000/sysdyn/sysdyn:<git-sha>`, pushed with `make push`. |
| Kubernetes service | The Deployment + NodePort Service (30840) in the hub's `clusters/k8s-fleet/apps/sysdyn/`, synced by Argo CD. |
| Portal entry | The Fleet Portal card for SysDyn, generated from the Service's `portal/*` annotations and its NodePort. |
| MCP server (planned) | A server that exposes the web app's operations (run simulations, create and remove models, …) to agents. Tracked as GitHub issue #5. |
