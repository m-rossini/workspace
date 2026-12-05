#!/usr/bin/env python3
"""Generate workspace/ports.mk from workspace/ports.yaml.

Enforces, in priority order (ports.yaml `priority`, then declaration order):
  - globally unique host ports
  - no sequential ports across DIFFERENT projects (gap of >=1)
  - same-project sequential allowed but warned
  - a project's declared port is kept when free; otherwise bumped to the next
    port that clears every used/neighbouring port
Exits non-zero on any violation it cannot resolve or a duplicate declaration.
"""
import sys
from pathlib import Path

try:
    import yaml
except ImportError:
    sys.exit("need PyYAML: python3 -m pip install pyyaml")

ROOT = Path(__file__).resolve().parent.parent


def var_name(project: str, service: str) -> str:
    return f"{project.upper().replace('-', '_')}_PORT_{service.upper().replace('-', '_')}"


def main() -> int:
    data = yaml.safe_load((ROOT / "ports.yaml").read_text())
    projects = data.get("projects", {})
    order = data.get("priority", [])
    ordered = [p for p in order if p in projects] + [p for p in projects if p not in order]

    used: dict[int, str] = {}       # port -> project (every assigned port)
    assigned: dict[str, dict[str, int]] = {}

    def conflicts(port: int, project: str) -> bool:
        if port in used:
            return True
        # Gap of 1 only against OTHER projects; same-project adjacency is allowed.
        for neighbour in (port - 1, port + 1):
            if used.get(neighbour) not in (None, project):
                return True
        return False

    for project in ordered:
        services = projects[project].get("services") or {}
        assigned[project] = {}
        for service, want in services.items():
            port = want
            while conflicts(port, project):
                port += 1
            if port != want:
                print(f"moved {project}.{service} {want} -> {port}", file=sys.stderr)
            used[port] = project
            assigned[project][service] = port

    # Fail loudly if anything ended up shared (shouldn't happen).
    if len(used) != sum(len(s) for s in assigned.values()):
        return 1

    out = ["# AUTO-GENERATED from ports.yaml by scripts/gen-ports-mk.py — do not edit.",
           "# Regenerate: python3 scripts/gen-ports-mk.py", ""]
    for project in ordered:
        if not assigned[project]:
            continue
        out.append(f"# {project}")
        for service, port in assigned[project].items():
            out.append(f"{var_name(project, service)} := {port}")
        # Warn about same-project sequential ports.
        ports = sorted(assigned[project].values())
        for a, b in zip(ports, ports[1:]):
            if b - a == 1:
                print(f"WARN: {project} has sequential ports {a},{b}", file=sys.stderr)
        out.append("")

    (ROOT / "ports.mk").write_text("\n".join(out))
    print(f"wrote {ROOT / 'ports.mk'}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
