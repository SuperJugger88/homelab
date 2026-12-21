# homelab

Entry point to the homelab: every segment is its own repository, pinned here as a Git submodule
that tracks its `main` branch.

| Repository | Segment | Core Stack |
| --- | --- | --- |
| [`iac`](https://github.com/superjugger88/iac) | Foundation & stateful APIs | Pulumi (TypeScript): Talos Linux bootstrap, OpenBao auth/PKI/KV, Zitadel OIDC/SAML clients, GitHub CI vars |
| [`gitops`](https://github.com/superjugger88/gitops) | Cluster state | Argo CD (App-of-Apps), Cilium, Cert/Trust-Manager, CloudNativePG, Kyverno, OpenBao + ESO, Zitadel, Artifact Keeper, ARC self-hosted runners, Dagger Engine, Renovate, Argo Rollouts, Kargo, Crossplane, Backstage, VictoriaMetrics + VictoriaLogs + VictoriaTraces + OTel + Vector + Robusta |
| [`ci-flow`](https://github.com/superjugger88/ci-flow) | CI | Dagger 1.0 preset (`_base`), Dang module (`ci-flow`), reusable GitHub/GitLab adapters |
| [`provision`](https://github.com/superjugger88/provision) | Off-cluster hosts | Salt states (`states/`) and Flox environments per host role (`ops`, `salt`) |

## Bootstrap Order

1. `iac` (`enableCluster=true`) — Talos cluster + Cilium + Argo CD + `homelab` root App-of-Apps.
2. `gitops` — Argo CD reconciles waves `-3` → `2` (OpenBao, Zitadel, Artifact Keeper, observability, CI, IDP).
3. `iac` (`enablePlatform=true`, `enableGitHub=true`) — seeds OpenBao auth/PKI, creates Zitadel OIDC/SAML apps into OpenBao KV, wires GitHub variables to in-cluster `dagger-engine` and `artifact-keeper`.
4. `provision` — configures any non-cluster Linux hosts via Salt + Flox.

## Use

```sh
git clone --recurse-submodules https://github.com/superjugger88/homelab.git
cd homelab && mise install   # just
just tools                    # each repository's mise toolchain
just update                   # every repository to the latest main
just pin                      # record those commits here
```
