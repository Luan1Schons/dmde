#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
BASE_SH="$REPO_ROOT/distrobox/lib/base.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$HOME/.oh-my-zsh"
    mkdir -p "$REPO_ROOT/dotfiles/laravel"
    touch "$REPO_ROOT/dotfiles/laravel/.zshrc"
    touch "$REPO_ROOT/dotfiles/base.zshrc"

    add_mock pacman
    add_mock sudo
    add_mock curl
    add_mock chsh
    add_mock sh
    add_mock zsh
    add_mock which "0" "/usr/bin/zsh"

    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "base.sh: exits 1 if STACK is not set" {
    unset STACK
    run bash "$BASE_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"STACK"* ]]
}

@test "base.sh: runs pacman -Syu" {
    export STACK="laravel"
    bash "$BASE_SH"
    assert_called_with "pacman -Syu"
}

@test "base.sh: installs base packages including zsh" {
    export STACK="laravel"
    bash "$BASE_SH"
    assert_called_with "pacman -S --noconfirm --needed"
    assert_called_with "zsh"
}

@test "base.sh: calls chsh to set zsh as default shell" {
    export STACK="laravel"
    bash "$BASE_SH"
    assert_called_with "chsh -s"
}

@test "base.sh: succeeds even when zsh is not in /etc/shells" {
    export STACK="laravel"
    add_mock grep "1"
    run bash "$BASE_SH"
    [ "$status" -eq 0 ]
}

@test "base.sh: creates .zshrc symlink pointing to stack dotfile" {
    export STACK="laravel"
    bash "$BASE_SH"
    [ -L "$HOME/.zshrc" ]
    [[ "$(readlink "$HOME/.zshrc")" == "$REPO_ROOT/dotfiles/laravel/.zshrc" ]]
}

@test "base.sh: creates .zshrc_base symlink pointing to base.zshrc" {
    export STACK="laravel"
    bash "$BASE_SH"
    [ -L "$HOME/.zshrc_base" ]
    [[ "$(readlink "$HOME/.zshrc_base")" == "$REPO_ROOT/dotfiles/base.zshrc" ]]
}

@test "base.sh: creates .zshrc.d directory" {
    export STACK="laravel"
    bash "$BASE_SH"
    [ -d "$HOME/.zshrc.d" ]
}

@test "base.sh: creates dmde symlink in ~/.local/bin" {
    export STACK="laravel"
    bash "$BASE_SH"
    [ -L "$HOME/.local/bin/dmde" ]
    [[ "$(readlink "$HOME/.local/bin/dmde")" == "$REPO_ROOT/dmde" ]]
}
