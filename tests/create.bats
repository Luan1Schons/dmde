#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
CREATE_SH="$REPO_ROOT/create.sh"

setup() {
    setup_mocks
    add_mock distrobox
    export HOME
    HOME="$(mktemp -d)"
    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "create.sh: exits 1 with no arguments" {
    run bash "$CREATE_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage"* ]]
}

@test "create.sh: exits 1 for unknown stack" {
    run bash "$CREATE_SH" "notastack"
    [ "$status" -eq 1 ]
    [[ "$output" == *"notastack"* ]]
}

@test "create.sh: calls distrobox create with correct container name and image" {
    bash "$CREATE_SH" laravel
    assert_called_with "distrobox create --name dev-laravel --image archlinux:latest"
}

@test "create.sh: uses ubuntu:22.04 image for php74 stack" {
    bash "$CREATE_SH" php74
    assert_called_with "distrobox create --name dev-php74 --image ubuntu:22.04"
}

@test "create.sh: uses ubuntu:22.04 image for php84 stack" {
    bash "$CREATE_SH" php84
    assert_called_with "distrobox create --name dev-php84 --image ubuntu:22.04"
}

@test "create.sh: calls distrobox enter with setup.sh path" {
    bash "$CREATE_SH" laravel
    assert_called_with "distrobox enter dev-laravel"
    assert_called_with "distrobox/laravel/setup.sh"
}

@test "create.sh: uses custom name when provided" {
    bash "$CREATE_SH" laravel my-api
    assert_called_with "distrobox create --name my-api --image archlinux:latest"
    assert_called_with "distrobox enter my-api"
}

@test "create.sh: defaults to dev-<stack> when no name given" {
    bash "$CREATE_SH" laravel
    assert_called_with "distrobox create --name dev-laravel --image archlinux:latest"
}

@test "create.sh: records stack in container marker file" {
    bash "$CREATE_SH" laravel
    [ -f "$HOME/.local/share/dev-env/containers/dev-laravel/stack" ]
    [[ "$(cat "$HOME/.local/share/dev-env/containers/dev-laravel/stack")" == "laravel" ]]
}

@test "create.sh: records stack for custom-named container" {
    bash "$CREATE_SH" laravel my-api
    [ -f "$HOME/.local/share/dev-env/containers/my-api/stack" ]
    [[ "$(cat "$HOME/.local/share/dev-env/containers/my-api/stack")" == "laravel" ]]
}

@test "create.sh: cleans up stale extras tracking on recreate" {
    mkdir -p "$HOME/.local/share/dev-env/extras/dev-laravel"
    touch "$HOME/.local/share/dev-env/extras/dev-laravel/brew"
    bash "$CREATE_SH" laravel
    [[ ! -d "$HOME/.local/share/dev-env/extras/dev-laravel" ]]
}

@test "create.sh: removes drop-in when recreating and extra is unique to container" {
    mkdir -p "$HOME/.local/share/dev-env/extras/dev-laravel"
    touch "$HOME/.local/share/dev-env/extras/dev-laravel/brew"
    mkdir -p "$HOME/.zshrc.d"
    touch "$HOME/.zshrc.d/brew.zsh"
    bash "$CREATE_SH" laravel
    [[ ! -f "$HOME/.zshrc.d/brew.zsh" ]]
}

@test "create.sh: keeps drop-in when another container uses same extra" {
    mkdir -p "$HOME/.local/share/dev-env/extras/dev-laravel"
    touch "$HOME/.local/share/dev-env/extras/dev-laravel/brew"
    mkdir -p "$HOME/.local/share/dev-env/extras/dev-python"
    touch "$HOME/.local/share/dev-env/extras/dev-python/brew"
    mkdir -p "$HOME/.zshrc.d"
    touch "$HOME/.zshrc.d/brew.zsh"
    bash "$CREATE_SH" laravel
    [[ -f "$HOME/.zshrc.d/brew.zsh" ]]
}
