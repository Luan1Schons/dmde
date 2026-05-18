#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    local available
    available="$(find "${REPO_ROOT}/extras" -mindepth 1 -maxdepth 1 -type d -printf '%f ' 2>/dev/null || true)"
    echo "Usage: $0 <container> <extra>"
    echo "Available extras: ${available}"
}

if [[ $# -lt 2 ]]; then
    echo "ERROR: Missing arguments." >&2
    usage >&2
    exit 1
fi

CONTAINER="$1"
EXTRA="$2"

if ! distrobox list 2>/dev/null | grep -q "${CONTAINER}"; then
    echo "ERROR: Container '${CONTAINER}' not found. Run: distrobox list" >&2
    exit 1
fi

EXTRA_SCRIPT="${REPO_ROOT}/extras/${EXTRA}/install.sh"
if [[ ! -f "${EXTRA_SCRIPT}" ]]; then
    echo "ERROR: Unknown extra '${EXTRA}'. No script at ${EXTRA_SCRIPT}." >&2
    usage >&2
    exit 1
fi

MARKER_DIR="${HOME}/.local/share/dev-env/extras/${CONTAINER}"

mark_installed() {
    mkdir -p "${MARKER_DIR}"
    touch "${MARKER_DIR}/$1"
}

install_extra() {
    local name="$1"
    local script="${REPO_ROOT}/extras/${name}/install.sh"
    local marker="${MARKER_DIR}/${name}"

    if [[ -f "${marker}" ]]; then
        echo "  [${name}] already installed, skipping."
        return 0
    fi

    if [[ ! -f "${script}" ]]; then
        echo "ERROR: Dependency '${name}' has no install script at ${script}." >&2
        exit 1
    fi

    local deps=()
    local depends_line
    depends_line="$(grep '^DEPENDS=' "${script}" | head -1)"
    if [[ -n "${depends_line}" ]]; then
        # shellcheck disable=SC2154
        eval "${depends_line}"
        deps=("${DEPENDS[@]:-}")
    fi

    for dep in "${deps[@]}"; do
        [[ -n "${dep}" ]] && install_extra "${dep}"
    done

    echo "Installing '${name}' in '${CONTAINER}'..."
    distrobox run --name "${CONTAINER}" -- bash "${script}"
    mark_installed "${name}"
    echo "  [${name}] done."
}

install_extra "${EXTRA}"
