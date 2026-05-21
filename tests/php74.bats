#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
SETUP_SH="$REPO_ROOT/distrobox/php74/setup.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$HOME/.oh-my-zsh"
    mkdir -p "$REPO_ROOT/dotfiles/php74"
    touch "$REPO_ROOT/dotfiles/php74/.zshrc" "$REPO_ROOT/dotfiles/base.zshrc"

    add_mock sudo
    add_mock curl
    add_mock sh
    add_mock zsh
    add_mock which "0" "/usr/bin/zsh"
    local mock_file="${MOCK_BIN}/php7.4"
    printf '#!/usr/bin/env bash\necho "php7.4 $*" >> "%s"\ncat > /dev/null\nexit 0\n' \
        "${MOCK_CALLS_LOG}" > "${mock_file}"
    chmod +x "${mock_file}"

    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "php74/setup.sh: exits 0" {
    run bash "$SETUP_SH"
    [ "$status" -eq 0 ]
}

@test "php74/setup.sh: adds ondrej/php ppa" {
    bash "$SETUP_SH"
    assert_called_with "ppa:ondrej/php"
}

@test "php74/setup.sh: installs php7.4-cli via apt-get" {
    bash "$SETUP_SH"
    assert_called_with "php7.4-cli"
}

@test "php74/setup.sh: installs extensions from extensions file" {
    bash "$SETUP_SH"
    assert_called_with "php7.4-gd"
}

@test "php74/setup.sh: installs composer" {
    bash "$SETUP_SH"
    assert_called_with "--filename=composer"
}
