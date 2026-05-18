#!/usr/bin/env bash
# Shared bats helpers for mocking shell commands via PATH injection.

MOCK_BIN=""

setup_mocks() {
    MOCK_BIN="$(mktemp -d)"
    export PATH="$MOCK_BIN:$PATH"
    export MOCK_CALLS_LOG="$MOCK_BIN/calls.log"
    touch "$MOCK_CALLS_LOG"
}

teardown_mocks() {
    [[ -n "$MOCK_BIN" ]] && rm -rf "$MOCK_BIN"
}

# add_mock <name> [exit_code] [stdout_output]
add_mock() {
    local name="$1"
    local exit_code="${2:-0}"
    local out="${3:-}"
    cat > "$MOCK_BIN/$name" << EOF
#!/usr/bin/env bash
echo "$name \$*" >> "\$MOCK_CALLS_LOG"
[[ -n "$out" ]] && echo "$out"
exit $exit_code
EOF
    chmod +x "$MOCK_BIN/$name"
}

assert_called_with() {
    local pattern="$1"
    grep -q "$pattern" "$MOCK_CALLS_LOG"
}
