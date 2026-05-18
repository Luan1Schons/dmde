#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
CREATE_SH="$REPO_ROOT/create.sh"

setup() {
    setup_mocks
    add_mock distrobox
    export REPO_ROOT
}

teardown() {
    teardown_mocks
}

@test "create.sh: exits 1 with no arguments" {
    run bash "$CREATE_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage"* ]]
}

@test "create.sh: exits 1 for unknown stack" {
    run bash "$CREATE_SH" "notastack"
    [ "$status" -eq 1 ]
    [[ "$output" == *"notastack"* ]]
}

@test "create.sh: calls distrobox create with correct container name and image" {
    bash "$CREATE_SH" laravel
    assert_called_with "distrobox create --name dev-laravel --image archlinux:latest"
}

@test "create.sh: calls distrobox run with setup.sh path" {
    bash "$CREATE_SH" laravel
    assert_called_with "distrobox run --name dev-laravel"
    assert_called_with "distrobox/laravel/setup.sh"
}
