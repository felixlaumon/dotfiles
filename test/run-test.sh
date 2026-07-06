#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

IMAGE="dotfiles-test-arch"
REPO_ROOT="$(cd .. && pwd)"

echo "=== Building Docker image: $IMAGE ==="
docker build -t "$IMAGE" -f Dockerfile.arch .

echo ""
echo "=== Running tests ==="
docker run --rm \
    -e CHEZMOI_SOURCE=/chezmoi-src \
    -v "$REPO_ROOT:/chezmoi-src:ro" \
    -v "$PWD/dotfiles.bats:/home/testuser/dotfiles.bats:ro" \
    "$IMAGE" \
    bats /home/testuser/dotfiles.bats
