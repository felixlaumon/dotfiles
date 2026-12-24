#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

REPO_ROOT="$(cd .. && pwd)"

for distro in arch debian ubuntu fedora; do
    image="dotfiles-test-$distro"
    dockerfile="Dockerfile.$distro"

    echo "=== Building Docker image: $image ==="
    docker build --pull --no-cache -t "$image" -f "$dockerfile" .

    echo "=== Running tests: $distro ==="
    docker run --rm \
        -e CHEZMOI_SOURCE=/chezmoi-src \
        -v "$REPO_ROOT:/chezmoi-src:ro" \
        -v "$PWD/dotfiles.bats:/home/testuser/dotfiles.bats:ro" \
        "$image" \
        bats /home/testuser/dotfiles.bats
done
