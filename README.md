# homelab

Entry point to the homelab: every segment is its own repository, pinned here as a Git submodule
that tracks its `main` branch.

| Repository | Segment |
| --- | --- |
| [`ci-flow`](https://github.com/superjugger88/ci-flow) | CI: Dagger preset and modules for every repository |
| [`gitops`](https://github.com/superjugger88/gitops) | Desired cluster state, reconciled by Argo CD |
| [`iac`](https://github.com/superjugger88/iac) | Foundation and bootstrap with Pulumi, Talos clusters |
| [`provision`](https://github.com/superjugger88/provision) | Hosts outside the cluster: Salt; Flox environments per host role |

## Use

```sh
git clone --recurse-submodules https://github.com/superjugger88/homelab.git
cd homelab && mise install   # just
just tools                    # each repository's mise toolchain
just update                   # every repository to the latest main
just pin                      # record those commits here
```

Renovate (deployed by `gitops`) moves the pins to the latest `main` on its own (`git-submodules` manager).
Work happens inside each repository; homelab only records which commits belong together.
