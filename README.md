# homelab

Entry point to the homelab: every segment is its own repository, pinned here as a Git submodule
that tracks its `main` branch.

| Repository | Segment | Core Stack |
| --- | --- | --- |
| [`iac`](https://github.com/superjugger88/iac) | Foundation & stateful APIs | Pulumi (Go): Talos Linux bootstrap, OpenBao auth/PKI/KV, Zitadel OIDC/SAML clients, Artifact Keeper, GitLab group/runner/CI vars (stacks `cluster` + `platform`) |
| [`gitops`](https://github.com/superjugger88/gitops) | Cluster state | Argo CD `ApplicationSet`s (platform `RollingSync` + Kargo-promoted apps) + AppProjects, tuppr upgrades, Cilium Gateway API (no `ingress-nginx`) + Tetragon, ExternalDNS, Cert/Trust-Manager, OpenEBS LocalPV, CloudNativePG, RustFS S3 (Crossplane buckets) + Velero + CNPG Barman + OpenBao snapshots, Kyverno (PSA, resources, offline Cosign), OpenBao + ESO, Zitadel, Artifact Keeper, GitLab Runner + Dagger Engine, Renovate, Argo Rollouts, KEDA, Kargo, Crossplane, Backstage, VictoriaMetrics/Logs/Traces + OTel + Vector + Robusta |
| [`ci-flow`](https://github.com/superjugger88/ci-flow) | CI | Dagger 1.0 preset (`_base`), Go module (`ci-flow`), GitLab CI component (internal CI) and GitHub reusable workflow (hosted runners) |
| [`provision`](https://github.com/superjugger88/provision) | Off-cluster hosts | Salt states (seal OpenBao, Pulumi state store, Knot DNS, GitLab CE) and Flox environments per host role |

## Bootstrap Order

0. `provision` role `seal` — the seal OpenBao outside the cluster; `bao operator init` it once (Shamir).
1. `iac` stack `cluster` — Talos cluster (image
   pulls through Artifact Keeper, falling back upstream until it runs) + Cilium LB pool + transit unseal key and token on
   the seal host + Argo CD + the `homelab` root `Application` (`appsets/`).
2. `gitops` — the `platform` `ApplicationSet` reconciles waves `-4` → `3`. Once OpenBao is up, `bao operator init`
   once (it auto-unseals afterwards) and seed the manual keys listed in `iac`.
3. `iac` stack `platform` — OpenBao auth/PKI/KV and generated secrets, DNS TSIG key, Salt access, Zitadel OIDC/SAML
   apps; then stack `cluster` again with `platformStack` set: internal CA on Talos, Cosign public key, Artifact Keeper
   mirrors for charts.
4. `provision` — Salt + Flox on the remaining off-cluster hosts: Knot DNS (ExternalDNS writes to it) and GitLab CE.
5. `iac` stack `platform` with `enableGitLab` — GitLab group, the in-cluster runner's token, CI/CD variables, the
   OpenBao signing role and one GitLab project per repository: gitops `git-mirror` copies GitHub into them, their
   pipelines (ci-flow component, `pulumi preview` and daily drift in `iac`) report back as GitHub commit statuses.
6. Day 2 — bump Talos/Kubernetes in `gitops/upgrades/` (Renovate does it) and tuppr rolls the nodes.

Disaster recovery follows the same order from the two hosts that outlive the cluster (seal OpenBao, Pulumi state
store), restoring OpenBao, databases and volumes from RustFS once gitops has synced. `mise run bootstrap` walks it step by step.

## Use

```sh
git clone --recurse-submodules https://github.com/superjugger88/homelab.git
cd homelab && mise trust
mise run tools                # each repository's mise toolchain
mise run check                # every repository's local checks (seconds; CI runs the Dagger gate)
mise run update               # every repository to the latest main
mise run pin                  # record those commits here (pull request, merged by gh)
mise run bootstrap [step]     # bootstrap / disaster-recovery runbook, resumable
```
