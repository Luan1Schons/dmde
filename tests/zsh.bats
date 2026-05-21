#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
INSTALL_SH="$REPO_ROOT/extras/core/zsh/install.sh"
UNINSTALL_SH="$REPO_ROOT/extras/core/zsh/uninstall.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    export REPO_ROOT
    export STACK="laravel"

    mkdir -p "$REPO_ROOT/dotfiles/laravel"
    touch "$REPO_ROOT/dotfiles/laravel/.zshrc"
    touch "$REPO_ROOT/dotfiles/base.zshrc"
    mkdir -p "$REPO_ROOT/dotfiles/zsh"
    touch "$REPO_ROOT/dotfiles/zsh/_dmde"

    add_mock sudo
    add_mock pacman
    add_mock curl
    add_mock sh
    add_mock zsh "0" "/usr/bin/zsh"
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "zsh/install.sh: exits 1 when STACK not set" {
    unset STACK
    run bash "$INSTALL_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"STACK"* ]]
}

@test "zsh/install.sh: installs zsh via pacman on Arch" {
    bash "$INSTALL_SH"
    assert_called_with "pacman -S --noconfirm --needed zsh"
}

@test "zsh/install.sh: creates .zshrc symlink pointing to stack dotfile" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.zshrc" ]
    [[ "$(readlink "$HOME/.zshrc")" == "$REPO_ROOT/dotfiles/laravel/.zshrc" ]]
}

@test "zsh/install.sh: creates .zshrc_base symlink pointing to base.zshrc" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.zshrc_base" ]
    [[ "$(readlink "$HOME/.zshrc_base")" == "$REPO_ROOT/dotfiles/base.zshrc" ]]
}

@test "zsh/install.sh: creates .zshrc.d directory" {
    bash "$INSTALL_SH"
    [ -d "$HOME/.zshrc.d" ]
}

@test "zsh/install.sh: links _dmde completion" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.zsh/completions/_dmde" ]
    [[ "$(readlink "$HOME/.zsh/completions/_dmde")" == "$REPO_ROOT/dotfiles/zsh/_dmde" ]]
}

@test "zsh/install.sh: writes .bash_profile exec block with markers" {
    bash "$INSTALL_SH"
    [ -f "$HOME/.bash_profile" ]
    grep -q "# >>> dmde:zsh-exec >>>" "$HOME/.bash_profile"
    grep -q "# <<< dmde:zsh-exec <<<" "$HOME/.bash_profile"
    grep -q 'exec ' "$HOME/.bash_profile"
}

@test "zsh/install.sh: is idempotent — does not duplicate .bash_profile block" {
    bash "$INSTALL_SH"
    bash "$INSTALL_SH"
    count="$(grep -c '# >>> dmde:zsh-exec >>>' "$HOME/.bash_profile")"
    [ "$count" -eq 1 ]
}

@test "zsh/uninstall.sh: removes the bash_profile exec block" {
    bash "$INSTALL_SH"
    bash "$UNINSTALL_SH"
    if [[ -f "$HOME/.bash_profile" ]]; then
        ! grep -q "dmde:zsh-exec" "$HOME/.bash_profile"
    fi
}

@test "zsh/uninstall.sh: removes .zshrc and .zshrc_base symlinks" {
    bash "$INSTALL_SH"
    bash "$UNINSTALL_SH"
    [[ ! -L "$HOME/.zshrc" ]]
    [[ ! -L "$HOME/.zshrc_base" ]]
}
