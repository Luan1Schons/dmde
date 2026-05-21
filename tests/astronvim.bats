#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
INSTALL_SH="$REPO_ROOT/extras/editors/astronvim/install.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    export REPO_ROOT
    export STACK="laravel"

    add_mock sudo
    add_mock pacman

    mkdir -p "$REPO_ROOT/dotfiles/astronvim/base/lua/plugins"
    touch "$REPO_ROOT/dotfiles/astronvim/base/init.lua"
    touch "$REPO_ROOT/dotfiles/astronvim/base/lua/lazy_setup.lua"
    mkdir -p "$REPO_ROOT/dotfiles/astronvim/stacks/laravel/stack_plugins"
    touch "$REPO_ROOT/dotfiles/astronvim/stacks/laravel/community.lua"
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "astronvim/install.sh: exits 1 when STACK not set" {
    unset STACK
    run bash "$INSTALL_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"STACK"* ]]
}

@test "astronvim/install.sh: exits 1 for unknown stack" {
    export STACK="unknown"
    run bash "$INSTALL_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"unknown"* ]]
}

@test "astronvim/install.sh: creates nvim config dir for stack" {
    bash "$INSTALL_SH"
    [ -d "$HOME/.config/nvim-laravel" ]
}

@test "astronvim/install.sh: symlinks init.lua from base" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.config/nvim-laravel/init.lua" ]
    [[ "$(readlink "$HOME/.config/nvim-laravel/init.lua")" == "$REPO_ROOT/dotfiles/astronvim/base/init.lua" ]]
}

@test "astronvim/install.sh: symlinks lazy_setup.lua from base" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.config/nvim-laravel/lua/lazy_setup.lua" ]
    [[ "$(readlink "$HOME/.config/nvim-laravel/lua/lazy_setup.lua")" == "$REPO_ROOT/dotfiles/astronvim/base/lua/lazy_setup.lua" ]]
}

@test "astronvim/install.sh: symlinks plugins dir from base" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.config/nvim-laravel/lua/plugins" ]
    [[ "$(readlink "$HOME/.config/nvim-laravel/lua/plugins")" == "$REPO_ROOT/dotfiles/astronvim/base/lua/plugins" ]]
}

@test "astronvim/install.sh: symlinks community.lua from stack" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.config/nvim-laravel/lua/community.lua" ]
    [[ "$(readlink "$HOME/.config/nvim-laravel/lua/community.lua")" == "$REPO_ROOT/dotfiles/astronvim/stacks/laravel/community.lua" ]]
}

@test "astronvim/install.sh: symlinks stack_plugins from stack" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.config/nvim-laravel/lua/stack_plugins" ]
    [[ "$(readlink "$HOME/.config/nvim-laravel/lua/stack_plugins")" == "$REPO_ROOT/dotfiles/astronvim/stacks/laravel/stack_plugins" ]]
}

@test "astronvim/install.sh: writes NVIM_APPNAME to bashrc.d" {
    bash "$INSTALL_SH"
    [ -f "$HOME/.bashrc.d/astronvim.sh" ]
    grep -q 'NVIM_APPNAME="nvim-laravel"' "$HOME/.bashrc.d/astronvim.sh"
}

@test "astronvim/install.sh: writes NVIM_APPNAME to zshrc.d" {
    bash "$INSTALL_SH"
    [ -f "$HOME/.zshrc.d/astronvim.zsh" ]
    grep -q 'NVIM_APPNAME="nvim-laravel"' "$HOME/.zshrc.d/astronvim.zsh"
}
