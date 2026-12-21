set shell := ["bash", "-euo", "pipefail", "-c"]

repos := "ci-flow gitops iac provision"

# List recipes
default:
    @just --list

# Clone every repository at the commit homelab pins
init:
    git submodule update --init

# Move every repository to the latest commit of its main branch
update:
    git submodule update --init --remote

# Pin the checked-out commits in homelab through a merged pull request (main accepts no direct pushes;
# jj does not write submodule pointers, so git commits them)
pin:
    #!/usr/bin/env bash
    set -euo pipefail
    if git diff --quiet HEAD -- {{ repos }}; then echo "pins are up to date"; exit 0; fi
    branch="pin/$(date -u +%Y%m%d-%H%M%S)"
    git switch -q -c "$branch"
    git commit -q -m "chore: pin repositories" -- {{ repos }}
    git push -q -u origin "$branch"
    gh pr create --fill --base main --head "$branch"
    gh pr merge "$branch" --squash --delete-branch
    if [ -d .jj ]; then jj git fetch; fi

# Install every repository's team toolchain
tools:
    for r in {{ repos }}; do (cd "$r" && mise install); done

# Pinned commit, branch and state of every repository
status:
    git submodule status
