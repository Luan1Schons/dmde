#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
BASE_UBUNTU_SH="$REPO_ROOT/distrobox/lib/base-ubuntu.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$HOME/.oh-my-zsh"
    mkdir -p "$REPO_ROOT/dotfiles/php74"
    touch "$REPO_ROOT/dotfiles/php74/.zshrc"
    touch "$REPO_ROOT/dotfiles/base.zshrc"

    add_mock sudo
    add_mock curl
    add_mock sh
    add_mock zsh
    add_mock which "0" "/usr/bin/zsh"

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

@test "base-ubuntu.sh: installs base packages including zsh" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    assert_called_with "apt-get install"
    assert_called_with "zsh"
}

@test "base-ubuntu.sh: configures zsh via .bash_profile (no chsh)" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    [ -f "$HOME/.bash_profile" ]
    grep -q "zsh" "$HOME/.bash_profile"
}

@test "base-ubuntu.sh: creates .zshrc symlink pointing to stack dotfile" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    [ -L "$HOME/.zshrc" ]
    [[ "$(readlink "$HOME/.zshrc")" == "$REPO_ROOT/dotfiles/php74/.zshrc" ]]
}

@test "base-ubuntu.sh: creates .zshrc_base symlink pointing to base.zshrc" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    [ -L "$HOME/.zshrc_base" ]
    [[ "$(readlink "$HOME/.zshrc_base")" == "$REPO_ROOT/dotfiles/base.zshrc" ]]
}

@test "base-ubuntu.sh: creates dmde symlink in ~/.local/bin" {
    export STACK="php74"
    bash "$BASE_UBUNTU_SH"
    [ -L "$HOME/.local/bin/dmde" ]
    [[ "$(readlink "$HOME/.local/bin/dmde")" == "$REPO_ROOT/dmde" ]]
}
