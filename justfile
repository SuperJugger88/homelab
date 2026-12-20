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

# Pin the checked-out commits in homelab (jj does not write submodule pointers, so git commits them)
pin:
    git commit -m "chore: pin repositories" -- {{ repos }}
    jj bookmark set main -r @-

# Install every repository's team toolchain
tools:
    for r in {{ repos }}; do (cd "$r" && mise install); done

# Pinned commit, branch and state of every repository
status:
    git submodule status
