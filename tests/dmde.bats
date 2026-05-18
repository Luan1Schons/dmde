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

    add_mock distrobox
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

@test "dmde: exits 1 with no arguments" {
    run bash "$DMDE"
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage"* ]]
}

@test "dmde: help shows usage and exits 0" {
    run bash "$DMDE" help
    [ "$status" -eq 0 ]
    [[ "$output" == *"Usage"* ]]
    [[ "$output" == *"create"* ]]
    [[ "$output" == *"install"* ]]
    [[ "$output" == *"list"* ]]
}

@test "dmde: unknown command exits 1" {
    run bash "$DMDE" foobar
    [ "$status" -eq 1 ]
    [[ "$output" == *"foobar"* ]]
}

@test "dmde: list shows available extras" {
    run bash "$DMDE" list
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
    # set up distrobox mock to return dev-laravel in list
    cat > "$MOCK_BIN/distrobox" << 'EOF'
#!/usr/bin/env bash
echo "distrobox $*" >> "$MOCK_CALLS_LOG"
if [[ "$1" == "list" ]]; then
    echo "dev-laravel"
fi
EOF
    chmod +x "$MOCK_BIN/distrobox"

    run bash "$DMDE" install dev-laravel brew
    [ "$status" -eq 0 ]
    assert_called_with "distrobox enter dev-laravel"
    assert_called_with "extras/brew/install.sh"
}
