#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
BASE_SH="$REPO_ROOT/distrobox/lib/base.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$REPO_ROOT/dotfiles/laravel"
    touch "$REPO_ROOT/dotfiles/laravel/.bashrc"
    touch "$REPO_ROOT/dotfiles/base.bashrc"

    add_mock pacman
    add_mock sudo
    add_mock curl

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

@test "base.sh: installs base packages (bash-only, no zsh)" {
    export STACK="laravel"
    bash "$BASE_SH"
    assert_called_with "pacman -S --noconfirm --needed"
    assert_called_with "fzf"
    run bash -c "grep -F 'zsh' '$MOCK_CALLS_LOG'"
    [ "$status" -ne 0 ]
}

@test "base.sh: does not call chsh" {
    export STACK="laravel"
    bash "$BASE_SH"
    run bash -c "grep -F 'chsh ' '$MOCK_CALLS_LOG'"
    [ "$status" -ne 0 ]
}

@test "base.sh: creates .bashrc symlink pointing to stack dotfile" {
    export STACK="laravel"
    bash "$BASE_SH"
    [ -L "$HOME/.bashrc" ]
    [[ "$(readlink "$HOME/.bashrc")" == "$REPO_ROOT/dotfiles/laravel/.bashrc" ]]
}

@test "base.sh: creates .bashrc_base symlink pointing to base.bashrc" {
    export STACK="laravel"
    bash "$BASE_SH"
    [ -L "$HOME/.bashrc_base" ]
    [[ "$(readlink "$HOME/.bashrc_base")" == "$REPO_ROOT/dotfiles/base.bashrc" ]]
}

@test "base.sh: creates .bashrc.d directory" {
    export STACK="laravel"
    bash "$BASE_SH"
    [ -d "$HOME/.bashrc.d" ]
}

@test "base.sh: creates dmde symlink in ~/.local/bin" {
    export STACK="laravel"
    bash "$BASE_SH"
    [ -L "$HOME/.local/bin/dmde" ]
    [[ "$(readlink "$HOME/.local/bin/dmde")" == "$REPO_ROOT/dmde" ]]
}

@test "base.sh: writes .bash_profile that sources .bashrc" {
    export STACK="laravel"
    bash "$BASE_SH"
    [ -f "$HOME/.bash_profile" ]
    grep -q '\.bashrc' "$HOME/.bash_profile"
}

@test "base.sh: leaves existing .bash_profile alone" {
    export STACK="laravel"
    echo "custom user content" > "$HOME/.bash_profile"
    bash "$BASE_SH"
    grep -q "custom user content" "$HOME/.bash_profile"
}
