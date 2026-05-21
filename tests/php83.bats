#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
SETUP_SH="$REPO_ROOT/distrobox/php83/setup.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$HOME/.oh-my-zsh"
    mkdir -p "$REPO_ROOT/dotfiles/php83"
    touch "$REPO_ROOT/dotfiles/php83/.zshrc" "$REPO_ROOT/dotfiles/base.zshrc"

    add_mock pacman
    add_mock sudo
    add_mock curl
    add_mock chsh
    add_mock sh
    add_mock zsh
    add_mock php83
    add_mock which "0" "/usr/bin/zsh"

    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "php83/setup.sh: exits 0" {
    run bash "$SETUP_SH"
    [ "$status" -eq 0 ]
}

@test "php83/setup.sh: installs php83 via pacman" {
    bash "$SETUP_SH"
    assert_called_with "pacman -S --noconfirm --needed php83"
}

@test "php83/setup.sh: installs extensions from extensions file" {
    bash "$SETUP_SH"
    assert_called_with "php83-gd"
}

@test "php83/setup.sh: installs composer" {
    bash "$SETUP_SH"
    assert_called_with "--filename=composer"
}
