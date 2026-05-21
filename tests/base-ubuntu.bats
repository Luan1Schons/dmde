#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
BASE_UBUNTU_SH="$REPO_ROOT/distrobox/lib/base-ubuntu.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$REPO_ROOT/dotfiles/php74"
    touch "$REPO_ROOT/dotfiles/php74/.bashrc"
    touch "$REPO_ROOT/dotfiles/base.bashrc"

    add_mock sudo
    add_mock curl

    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "base-ubuntu.sh: exits 1 if STACK is not set" {
    unset STACK
    run bash "$BASE_UBUNTU_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"STACK"* ]]
}

@test "base-ubuntu.sh: runs apt-get update" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    assert_called_with "apt-get update"
}

@test "base-ubuntu.sh: installs base packages (bash-only, no zsh)" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    assert_called_with "apt-get install"
    assert_called_with "fzf"
    run bash -c "grep -F ' zsh ' '$MOCK_CALLS_LOG'"
    [ "$status" -ne 0 ]
}

@test "base-ubuntu.sh: writes .bash_profile that sources .bashrc" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    [ -f "$HOME/.bash_profile" ]
    grep -q '\.bashrc' "$HOME/.bash_profile"
    run grep -F "exec" "$HOME/.bash_profile"
    [ "$status" -ne 0 ]
}

@test "base-ubuntu.sh: creates .bashrc symlink pointing to stack dotfile" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    [ -L "$HOME/.bashrc" ]
    [[ "$(readlink "$HOME/.bashrc")" == "$REPO_ROOT/dotfiles/php74/.bashrc" ]]
}

@test "base-ubuntu.sh: creates .bashrc_base symlink pointing to base.bashrc" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    [ -L "$HOME/.bashrc_base" ]
    [[ "$(readlink "$HOME/.bashrc_base")" == "$REPO_ROOT/dotfiles/base.bashrc" ]]
}

@test "base-ubuntu.sh: creates .bashrc.d directory" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    [ -d "$HOME/.bashrc.d" ]
}

@test "base-ubuntu.sh: creates dmde symlink in ~/.local/bin" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    [ -L "$HOME/.local/bin/dmde" ]
    [[ "$(readlink "$HOME/.local/bin/dmde")" == "$REPO_ROOT/dmde" ]]
}
