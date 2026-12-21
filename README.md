# homelab

Entry point to the homelab: every segment is its own repository, pinned here as a Git submodule
that tracks its `main` branch.

| Repository | Segment | Core Stack |
| --- | --- | --- |
| [`iac`](https://github.com/superjugger88/iac) | Foundation & stateful APIs | Pulumi (Go): Talos Linux bootstrap, OpenBao auth/PKI/KV, Zitadel OIDC/SAML clients, GitHub CI vars |
| [`gitops`](https://github.com/superjugger88/gitops) | Cluster state | Argo CD `ApplicationSet`s (platform `RollingSync` + Kargo-promoted apps) + AppProjects, tuppr upgrades, Cilium Gateway API (no `ingress-nginx`) + Tetragon, ExternalDNS, Cert/Trust-Manager, OpenEBS LocalPV, CloudNativePG, RustFS S3 (Crossplane buckets) + Velero + CNPG Barman + OpenBao snapshots, Kyverno (PSA, resources, offline Cosign), OpenBao + ESO, Zitadel, Artifact Keeper, ARC runners + Dagger Engine, Renovate, Argo Rollouts, KEDA, Kargo, Crossplane, Backstage, VictoriaMetrics/Logs/Traces + OTel + Vector + Robusta |
| [`ci-flow`](https://github.com/superjugger88/ci-flow) | CI | Dagger 1.0 preset (`_base`), Dang module (`ci-flow`), reusable GitHub/GitLab adapters |
| [`provision`](https://github.com/superjugger88/provision) | Off-cluster hosts | Salt states (Knot DNS for ExternalDNS) and Flox environments per host role (`ops`, `salt`) |

## Bootstrap Order

0. `provision` role `seal` — the seal OpenBao outside the cluster; `bao operator init` it once (Shamir).
1. `iac` (`enableCluster=true`, `loadBalancerCidr`, `sealAddress`, `sealToken`, `sealCaCertFile`) — Talos cluster (image
   pulls through Artifact Keeper, falling back upstream until it runs) + Cilium LB pool + transit unseal key and token on
   the seal host + Argo CD + the `homelab` root `Application` (`appsets/`).
2. `gitops` — the `platform` `ApplicationSet` reconciles waves `-4` → `3`. Once OpenBao is up, `bao operator init`
   once (it auto-unseals afterwards) and seed `secret/storage/rustfs` and the other manual keys listed in `iac`.
3. `iac` (`enablePlatform=true`, `saltMasterCidrs`, `enableGitHub=true`) — OpenBao auth/PKI/KV, DNS TSIG key, Salt
   AppRole, Zitadel OIDC/SAML apps, GitHub variables; with `enableCluster` still on, it also adds the internal CA to Talos.
4. `provision` — Salt + Flox on the remaining off-cluster hosts, including the Knot DNS server that ExternalDNS writes to.
5. Day 2 — bump Talos/Kubernetes in `gitops/upgrades/` (Renovate does it) and tuppr rolls the nodes.

## Use

```sh
git clone --recurse-submodules https://github.com/superjugger88/homelab.git
cd homelab && mise install   # just
just tools                    # each repository's mise toolchain
just update                   # every repository to the latest main
just pin                      # record those commits here (pull request, merged by gh)
```
