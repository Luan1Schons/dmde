#!/usr/bin/env bash
# Shared bats helpers for mocking shell commands via PATH injection.

MOCK_BIN=""

setup_mocks() {
    MOCK_BIN="$(mktemp -d)"
    export PATH="${MOCK_BIN}:${PATH}"
    export MOCK_CALLS_LOG="${MOCK_BIN}/calls.log"
    touch "${MOCK_CALLS_LOG}"
}

teardown_mocks() {
    [[ -n "${MOCK_BIN}" ]] && rm -rf "${MOCK_BIN}"
}

# add_mock <name> [exit_code] [stdout_output]
add_mock() {
    local name="$1"
    local exit_code="${2:-0}"
    local out="${3:-}"
    local mock_file="${MOCK_BIN}/${name}"
    {
        printf '#!/usr/bin/env bash\n'
        # SC2016 is intentional: $* and $MOCK_CALLS_LOG must expand at mock runtime
        printf 'echo "%s $*" >> "$MOCK_CALLS_LOG"\n' "${name}"
        if [[ -n "${out}" ]]; then
            printf 'echo %q\n' "${out}"
        fi
        printf 'exit %s\n' "${exit_code}"
    } > "${mock_file}"
    chmod +x "${mock_file}"
}

assert_called_with() {
    local pattern="$1"
    grep -qF -- "${pattern}" "${MOCK_CALLS_LOG}"
}
