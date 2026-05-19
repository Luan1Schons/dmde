#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
SETUP_SH="$REPO_ROOT/distrobox/python/setup.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$HOME/.oh-my-zsh"
    mkdir -p "$REPO_ROOT/dotfiles/python"
    touch "$REPO_ROOT/dotfiles/python/.zshrc" "$REPO_ROOT/dotfiles/base.zshrc"

    add_mock pacman
    add_mock sudo
    add_mock curl
    add_mock chsh
    add_mock sh
    add_mock pyenv
    add_mock which "0" "/usr/bin/zsh"

    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "python/setup.sh: exits 0" {
    run bash "$SETUP_SH"
    [ "$status" -eq 0 ]
}

@test "python/setup.sh: installs pyenv" {
    bash "$SETUP_SH"
    assert_called_with "pyenv"
}

@test "python/setup.sh: installs python-poetry" {
    bash "$SETUP_SH"
    assert_called_with "python-poetry"
}

@test "python/setup.sh: installs python version via pyenv" {
    bash "$SETUP_SH"
    assert_called_with "pyenv install"
}

@test "python/setup.sh: sets global python version" {
    bash "$SETUP_SH"
    assert_called_with "pyenv global"
}
