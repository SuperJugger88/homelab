# AGENTS.md

Superproject: `ci-flow`, `gitops`, `iac`, `provision` are Git submodules tracking `main`.
Each has its own rules; read its `AGENTS.md` before editing it.

- Change a segment inside its own repository and push it there, never through homelab.
- Version control is jj (colocated). jj does not write submodule pointers: change them only with
  `just update` / `just pin` (git), then push with `jj git push -b main`.
- Submodule URLs are relative (`../<repo>.git`): they follow homelab's own remote and protocol.
- One segment, one concern: CI in `ci-flow`, cluster state in `gitops`, foundation in `iac`,
  hosts outside the cluster in `provision`. Do not duplicate tools or config across them.
