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

    # distrobox mock: list prints pipe-separated table, other subcommands log and exit 0
    cat > "$MOCK_BIN/distrobox" << 'EOF'
#!/usr/bin/env bash
echo "distrobox $*" >> "$MOCK_CALLS_LOG"
if [[ "$1" == "list" ]]; then
    printf "ID           | NAME                 | STATUS       | IMAGE\n"
    printf "abc123       | dev-laravel          | Up 2 hours   | archlinux:latest\n"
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

@test "dmde: stacks lists available stacks" {
    run bash "$DMDE" stacks
    [ "$status" -eq 0 ]
    [[ "$output" == *"laravel"* ]]
    [[ "$output" == *"python"* ]]
    [[ "$output" == *"php83"* ]]
    [[ "$output" == *"STACK"* ]]
}

@test "dmde: list calls distrobox list" {
    run bash "$DMDE" list
    [ "$status" -eq 0 ]
    assert_called_with "distrobox list"
}

@test "dmde: list shows formatted container table" {
    run bash "$DMDE" list
    [ "$status" -eq 0 ]
    [[ "$output" == *"CONTAINER"* ]]
    [[ "$output" == *"STATUS"* ]]
    [[ "$output" == *"dev-laravel"* ]]
    [[ "$output" == *"archlinux:latest"* ]]
}

@test "dmde: enter calls distrobox enter" {
    run bash "$DMDE" enter dev-laravel
    assert_called_with "distrobox enter dev-laravel"
}

@test "dmde: rm calls distrobox rm with -f (force)" {
    run bash "$DMDE" rm dev-laravel
    assert_called_with "distrobox rm -f dev-laravel"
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

@test "dmde: create exits 1 with missing stack arg" {
    run bash "$DMDE" create
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage"* ]]
}

@test "dmde: create exits 1 for unknown stack and lists available ones" {
    run bash "$DMDE" create notastack
    [ "$status" -eq 1 ]
    [[ "$output" == *"Unknown stack"* ]]
    [[ "$output" == *"notastack"* ]]
    [[ "$output" == *"laravel"* ]]
}

@test "dmde: install dispatches to install.sh" {
    run bash "$DMDE" install dev-laravel brew
    [ "$status" -eq 0 ]
    assert_called_with "distrobox enter dev-laravel"
    assert_called_with "extras/core/brew/install.sh"
}

@test "dmde: status with no managed containers prints message" {
    run bash "$DMDE" status
    [ "$status" -eq 0 ]
    [[ "$output" == *"No managed containers found"* ]]
}

@test "dmde: status shows container with stack and no extras" {
    mkdir -p "$HOME/.local/share/dev-env/containers/dev-laravel"
    echo "laravel" > "$HOME/.local/share/dev-env/containers/dev-laravel/stack"
    run bash "$DMDE" status
    [ "$status" -eq 0 ]
    [[ "$output" == *"dev-laravel"* ]]
    [[ "$output" == *"laravel"* ]]
    [[ "$output" == *"—"* ]]
}

@test "dmde: status shows container with installed extras" {
    mkdir -p "$HOME/.local/share/dev-env/containers/dev-laravel"
    echo "laravel" > "$HOME/.local/share/dev-env/containers/dev-laravel/stack"
    mkdir -p "$HOME/.local/share/dev-env/extras/dev-laravel"
    touch "$HOME/.local/share/dev-env/extras/dev-laravel/brew"
    run bash "$DMDE" status
    [ "$status" -eq 0 ]
    [[ "$output" == *"dev-laravel"* ]]
    [[ "$output" == *"brew"* ]]
}

@test "dmde: uninstall exits 1 with missing extra arg" {
    run bash "$DMDE" uninstall dev-laravel
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage"* ]]
}

@test "dmde: uninstall exits 1 if extra is not installed" {
    mkdir -p "$HOME/.local/share/dev-env/containers/dev-laravel"
    echo "laravel" > "$HOME/.local/share/dev-env/containers/dev-laravel/stack"
    run bash "$DMDE" uninstall dev-laravel brew
    [ "$status" -eq 1 ]
    [[ "$output" == *"not installed"* ]]
}

@test "dmde: uninstall blocks if another installed extra depends on it" {
    mkdir -p "$HOME/.local/share/dev-env/extras/dev-laravel"
    touch "$HOME/.local/share/dev-env/extras/dev-laravel/neovim"
    touch "$HOME/.local/share/dev-env/extras/dev-laravel/astronvim"
    run bash "$DMDE" uninstall dev-laravel neovim
    [ "$status" -eq 1 ]
    [[ "$output" == *"required by astronvim"* ]]
}

@test "dmde: uninstall removes marker and prints success" {
    mkdir -p "$HOME/.local/share/dev-env/extras/dev-laravel"
    touch "$HOME/.local/share/dev-env/extras/dev-laravel/brew"
    run bash "$DMDE" uninstall dev-laravel brew
    [ "$status" -eq 0 ]
    [[ ! -f "$HOME/.local/share/dev-env/extras/dev-laravel/brew" ]]
    [[ "$output" == *"Uninstalled"* ]]
}

@test "dmde: rm cleans up container and extras tracking dirs" {
    mkdir -p "$HOME/.local/share/dev-env/containers/dev-laravel"
    echo "laravel" > "$HOME/.local/share/dev-env/containers/dev-laravel/stack"
    mkdir -p "$HOME/.local/share/dev-env/extras/dev-laravel"
    touch "$HOME/.local/share/dev-env/extras/dev-laravel/brew"
    run bash "$DMDE" rm dev-laravel
    [ "$status" -eq 0 ]
    [[ ! -d "$HOME/.local/share/dev-env/containers/dev-laravel" ]]
    [[ ! -d "$HOME/.local/share/dev-env/extras/dev-laravel" ]]
}

@test "dmde: rm removes bash and zsh drop-ins when no other container uses the extra" {
    mkdir -p "$HOME/.local/share/dev-env/extras/dev-laravel"
    touch "$HOME/.local/share/dev-env/extras/dev-laravel/brew"
    mkdir -p "$HOME/.bashrc.d" "$HOME/.zshrc.d"
    touch "$HOME/.bashrc.d/brew.sh" "$HOME/.zshrc.d/brew.zsh"
    run bash "$DMDE" rm dev-laravel
    [ "$status" -eq 0 ]
    [[ ! -f "$HOME/.bashrc.d/brew.sh" ]]
    [[ ! -f "$HOME/.zshrc.d/brew.zsh" ]]
}

@test "dmde: rm keeps drop-ins when another container uses the same extra" {
    mkdir -p "$HOME/.local/share/dev-env/extras/dev-laravel"
    touch "$HOME/.local/share/dev-env/extras/dev-laravel/brew"
    mkdir -p "$HOME/.local/share/dev-env/extras/dev-python"
    touch "$HOME/.local/share/dev-env/extras/dev-python/brew"
    mkdir -p "$HOME/.bashrc.d" "$HOME/.zshrc.d"
    touch "$HOME/.bashrc.d/brew.sh" "$HOME/.zshrc.d/brew.zsh"
    run bash "$DMDE" rm dev-laravel
    [ "$status" -eq 0 ]
    [[ -f "$HOME/.bashrc.d/brew.sh" ]]
    [[ -f "$HOME/.zshrc.d/brew.zsh" ]]
}

@test "dmde: rebuild exits 1 with missing container arg" {
    run bash "$DMDE" rebuild
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage"* ]]
}

@test "dmde: rebuild exits 1 if container has no stack marker" {
    run bash "$DMDE" rebuild dev-unknown
    [ "$status" -eq 1 ]
    [[ "$output" == *"not managed"* ]]
}

@test "dmde: rebuild calls distrobox rm then create with original stack" {
    mkdir -p "$HOME/.local/share/dev-env/containers/dev-laravel"
    echo "laravel" > "$HOME/.local/share/dev-env/containers/dev-laravel/stack"
    run bash "$DMDE" rebuild dev-laravel
    [ "$status" -eq 0 ]
    assert_called_with "distrobox rm -f dev-laravel"
    assert_called_with "distrobox create --name dev-laravel"
}

@test "dmde: rebuild accepts short name (without dev- prefix)" {
    mkdir -p "$HOME/.local/share/dev-env/containers/dev-laravel"
    echo "laravel" > "$HOME/.local/share/dev-env/containers/dev-laravel/stack"
    run bash "$DMDE" rebuild laravel
    [ "$status" -eq 0 ]
    assert_called_with "distrobox rm -f dev-laravel"
}

@test "dmde: logs exits 1 with missing container arg" {
    run bash "$DMDE" logs
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage"* ]]
}

@test "dmde: logs warns when no logs exist for container" {
    run bash "$DMDE" logs dev-laravel
    [ "$status" -eq 0 ]
    [[ "$output" == *"No logs"* ]]
}

@test "dmde: logs prints existing log content" {
    mkdir -p "$HOME/.local/share/dev-env/logs"
    echo "expected log content" > "$HOME/.local/share/dev-env/logs/dev-laravel.log"
    run bash "$DMDE" logs dev-laravel
    [ "$status" -eq 0 ]
    [[ "$output" == *"expected log content"* ]]
}

@test "dmde: logs accepts short name (without dev- prefix)" {
    mkdir -p "$HOME/.local/share/dev-env/logs"
    echo "short-name content" > "$HOME/.local/share/dev-env/logs/dev-laravel.log"
    run bash "$DMDE" logs laravel
    [ "$status" -eq 0 ]
    [[ "$output" == *"short-name content"* ]]
}

@test "dmde: create writes setup output to logs file" {
    run bash "$DMDE" create laravel
    [ "$status" -eq 0 ]
    [ -f "$HOME/.local/share/dev-env/logs/dev-laravel.log" ]
}

@test "dmde: rm writes output to logs file" {
    run bash "$DMDE" rm dev-laravel
    [ "$status" -eq 0 ]
    [ -f "$HOME/.local/share/dev-env/logs/dev-laravel.log" ]
}
