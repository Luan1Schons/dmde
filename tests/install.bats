#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
INSTALL_SH="$REPO_ROOT/install.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    export REPO_ROOT

    # distrobox mock: 'list' prints known containers, other subcommands log and exit 0
    cat > "$MOCK_BIN/distrobox" << 'EOF'
#!/usr/bin/env bash
echo "distrobox $*" >> "$MOCK_CALLS_LOG"
if [[ "$1" == "list" ]]; then
    echo "dev-laravel"
fi
EOF
    chmod +x "$MOCK_BIN/distrobox"
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "install.sh: exits 1 with no arguments" {
    run bash "$INSTALL_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage"* ]]
}

@test "install.sh: exits 1 when container does not exist" {
    run bash "$INSTALL_SH" "dev-noexist" "brew"
    [ "$status" -eq 1 ]
    [[ "$output" == *"dev-noexist"* ]]
}

@test "install.sh: exits 1 when extra does not exist" {
    run bash "$INSTALL_SH" "dev-laravel" "notanextra"
    [ "$status" -eq 1 ]
    [[ "$output" == *"notanextra"* ]]
}

@test "install.sh: runs brew extra (no deps) via distrobox run" {
    run bash "$INSTALL_SH" "dev-laravel" "brew"
    [ "$status" -eq 0 ]
    assert_called_with "distrobox enter dev-laravel"
    assert_called_with "extras/core/brew/install.sh"
}

@test "install.sh: installs neovim dep before astronvim" {
    bash "$INSTALL_SH" "dev-laravel" "astronvim"
    neovim_pos=$(grep -n "extras/core/neovim/install.sh" "$MOCK_CALLS_LOG" | head -1 | cut -d: -f1)
    astro_pos=$(grep -n "extras/editors/astronvim/install.sh" "$MOCK_CALLS_LOG" | head -1 | cut -d: -f1)
    [ "$neovim_pos" -lt "$astro_pos" ]
}

@test "install.sh: skips dep already marked as installed" {
    MARKER_DIR="$HOME/.local/share/dev-env/extras/dev-laravel"
    mkdir -p "$MARKER_DIR"
    touch "$MARKER_DIR/neovim"

    bash "$INSTALL_SH" "dev-laravel" "astronvim"

    run grep "extras/core/neovim/install.sh" "$MOCK_CALLS_LOG"
    [ "$status" -ne 0 ]
}

@test "install.sh: auto-resolves dev- prefix for container name" {
    run bash "$INSTALL_SH" "laravel" "brew"
    [ "$status" -eq 0 ]
    assert_called_with "distrobox enter dev-laravel"
}

@test "install.sh: installs multiple extras in one command" {
    bash "$INSTALL_SH" "dev-laravel" "brew" "neovim"
    assert_called_with "extras/core/brew/install.sh"
    assert_called_with "extras/core/neovim/install.sh"
}

@test "install.sh: list shows all available extras with deps" {
    run bash "$INSTALL_SH" list
    [ "$status" -eq 0 ]
    [[ "$output" == *"brew"* ]]
    [[ "$output" == *"neovim"* ]]
    [[ "$output" == *"git"* ]]
    [[ "$output" == *"depends:"* ]]
}

@test "install.sh: passes STACK env to extra script when marker exists" {
    mkdir -p "$HOME/.local/share/dev-env/containers/dev-laravel"
    echo "laravel" > "$HOME/.local/share/dev-env/containers/dev-laravel/stack"

    bash "$INSTALL_SH" "dev-laravel" "neovim"
    assert_called_with "STACK=laravel"
}

@test "install.sh: derives STACK from container name when marker missing" {
    bash "$INSTALL_SH" "dev-laravel" "neovim"
    assert_called_with "STACK=laravel"
}
