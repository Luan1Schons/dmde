#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
SETUP_SH="$REPO_ROOT/distrobox/php/setup.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$HOME/.oh-my-zsh"
    mkdir -p "$REPO_ROOT/dotfiles/php"
    touch "$REPO_ROOT/dotfiles/php/.zshrc" "$REPO_ROOT/dotfiles/base.zshrc"

    add_mock pacman
    add_mock sudo
    add_mock curl
    add_mock chsh
    add_mock sh
    add_mock zsh
    add_mock git
    add_mock phpenv
    add_mock php
    add_mock which "0" "/usr/bin/zsh"

    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "php/setup.sh: exits 0" {
    run bash "$SETUP_SH"
    [ "$status" -eq 0 ]
}

@test "php/setup.sh: clones phpenv" {
    bash "$SETUP_SH"
    assert_called_with "git clone https://github.com/phpenv/phpenv.git"
}

@test "php/setup.sh: clones php-build plugin" {
    bash "$SETUP_SH"
    assert_called_with "git clone https://github.com/php-build/php-build.git"
}

@test "php/setup.sh: installs php via phpenv" {
    bash "$SETUP_SH"
    assert_called_with "phpenv install"
}

@test "php/setup.sh: sets global php version" {
    bash "$SETUP_SH"
    assert_called_with "phpenv global"
}

@test "php/setup.sh: installs composer" {
    bash "$SETUP_SH"
    assert_called_with "--filename=composer"
}
