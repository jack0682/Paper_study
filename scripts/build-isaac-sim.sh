#!/usr/bin/env bash
set -euo pipefail

repo_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
image="${ISAAC_SIM_IMAGE:-paper-study-isaac-sim:5.1.0-coder}"

if ! command -v docker >/dev/null 2>&1; then
    echo 'Docker CLI is missing. Ask the Coder admin to enable Docker builds in this workspace.' >&2
    exit 1
fi
if ! docker info >/dev/null 2>&1; then
    echo 'Docker daemon is unavailable. Check the workspace builder and Docker access permissions.' >&2
    exit 1
fi

docker build --platform linux/amd64 --progress plain \
    --tag "$image" "$repo_root/docker/isaac-sim"
printf 'Built image: %s\n' "$image"
