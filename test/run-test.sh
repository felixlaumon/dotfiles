#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

REPO_ROOT="$(cd .. && pwd)"

current_image=""
current_container=""
cache_snapshot=""

cleanup_build_cache() {
    [[ -n "$cache_snapshot" ]] || return 0

    local id new_ids pass
    for pass in 1 2 3; do
        mapfile -t new_ids < <(comm -13 "$cache_snapshot" <(docker buildx du --format '{{.ID}}' 2>/dev/null | sort -u))
        ((${#new_ids[@]})) || break
        for id in "${new_ids[@]}"; do
            docker buildx prune -f --filter "id=$id" >/dev/null 2>&1 || true
        done
    done
    rm -f "$cache_snapshot"
    cache_snapshot=""
}

cleanup() {
    set +e
    if [[ -n "$current_container" ]]; then
        docker rm -f "$current_container" >/dev/null 2>&1
    fi
    if [[ -n "$current_image" ]]; then
        docker image rm -f "$current_image" >/dev/null 2>&1
    fi
    cleanup_build_cache
}
trap cleanup EXIT

if docker buildx du --format '{{.ID}}' >/dev/null 2>&1; then
    cache_snapshot=$(mktemp)
    docker buildx du --format '{{.ID}}' | sort -u >"$cache_snapshot"
fi

for distro in arch debian ubuntu fedora; do
    image="dotfiles-test-$distro"
    dockerfile="Dockerfile.$distro"
    docker image rm -f "$image" >/dev/null 2>&1 || true
    current_image="$image"

    echo "=== Building Docker image: $image ==="
    docker build --pull --no-cache -t "$image" -f "$dockerfile" .

    container="$image-run-$$"
    current_container="$container"
    echo "=== Running tests: $distro ==="
    docker run --rm --name "$container" \
        -e CHEZMOI_SOURCE=/chezmoi-src \
        -v "$REPO_ROOT:/chezmoi-src:ro" \
        -v "$PWD/dotfiles.bats:/home/testuser/dotfiles.bats:ro" \
        "$image" \
        bats /home/testuser/dotfiles.bats

    current_container=""
    docker image rm -f "$image" >/dev/null
    current_image=""
done
