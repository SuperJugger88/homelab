# AGENTS.md

Superproject: `ci-flow`, `gitops`, `iac`, `provision` are Git submodules tracking `main`.
Each has its own rules; read its `AGENTS.md` before editing it.

- Change a segment inside its own repository and merge it there, never through homelab.
- `main` of every repository accepts changes only through squash-merged pull requests (rulesets, no bypass):
  `dagger / check` must pass (segments); signed commits are not required.
  Renovate merges homelab's submodule pins by itself.
- Plain git or jj (colocated) both work. jj ignores submodules and never writes their pointers: change
  them only with `mise run update` / `mise run pin` (git underneath; `pin` opens and merges the pull request).
- Submodule URLs are relative (`../<repo>.git`): they follow homelab's own remote and protocol.
- One segment, one concern: CI in `ci-flow`, cluster state in `gitops`, foundation in `iac`,
  hosts outside the cluster in `provision`. Do not duplicate tools or config across them.
