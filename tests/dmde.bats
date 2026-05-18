#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
DMDE="$REPO_ROOT/dmde"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$HOME/.oh-my-zsh"
    mkdir -p "$REPO_ROOT/dotfiles/laravel"
    touch "$REPO_ROOT/dotfiles/laravel/.zshrc" "$REPO_ROOT/dotfiles/base.zshrc"

    # distrobox mock: list prints known containers, other subcommands log and exit 0
    cat > "$MOCK_BIN/distrobox" << 'EOF'
#!/usr/bin/env bash
echo "distrobox $*" >> "$MOCK_CALLS_LOG"
if [[ "$1" == "list" ]]; then
    echo "dev-laravel"
fi
EOF
    chmod +x "$MOCK_BIN/distrobox"

    add_mock pacman
    add_mock sudo
    add_mock curl
    add_mock chsh
    add_mock sh
    add_mock which "0" "/usr/bin/zsh"

    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "dmde: shows help and exits 0 with no arguments" {
    run bash "$DMDE"
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage"* ]]
}

@test "dmde: help shows all commands and exits 0" {
    run bash "$DMDE" help
    [ "$status" -eq 0 ]
    [[ "$output" == *"create"* ]]
    [[ "$output" == *"enter"* ]]
    [[ "$output" == *"rm"* ]]
    [[ "$output" == *"list"* ]]
    [[ "$output" == *"install"* ]]
    [[ "$output" == *"extras"* ]]
}

@test "dmde: unknown command exits 1" {
    run bash "$DMDE" foobar
    [ "$status" -eq 1 ]
    [[ "$output" == *"foobar"* ]]
}

@test "dmde: list calls distrobox list" {
    run bash "$DMDE" list
    [ "$status" -eq 0 ]
    assert_called_with "distrobox list"
}

@test "dmde: enter calls distrobox enter" {
    run bash "$DMDE" enter dev-laravel
    assert_called_with "distrobox enter dev-laravel"
}

@test "dmde: rm calls distrobox rm" {
    run bash "$DMDE" rm dev-laravel
    assert_called_with "distrobox rm dev-laravel"
}

@test "dmde: extras shows available extras" {
    run bash "$DMDE" extras
    [ "$status" -eq 0 ]
    [[ "$output" == *"brew"* ]]
    [[ "$output" == *"neovim"* ]]
    [[ "$output" == *"git"* ]]
}

@test "dmde: create dispatches to create.sh" {
    run bash "$DMDE" create laravel
    assert_called_with "distrobox create"
    assert_called_with "distrobox enter"
}

@test "dmde: install dispatches to install.sh" {
    run bash "$DMDE" install dev-laravel brew
    [ "$status" -eq 0 ]
    assert_called_with "distrobox enter dev-laravel"
    assert_called_with "extras/brew/install.sh"
}
