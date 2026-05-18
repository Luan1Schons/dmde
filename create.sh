#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    local stacks
    stacks="$(for d in "${REPO_ROOT}/distrobox"/*/; do
        name="$(basename "${d}")"
        [[ "${name}" == "lib" ]] && continue
        printf '%s ' "${name}"
    done)"
    echo "Usage: $0 <stack> [name]"
    echo "Available stacks: ${stacks}"
    echo "Tip: 'name' defaults to 'dev-<stack>' if not provided"
}

if [[ $# -eq 0 ]]; then
    echo "ERROR: No stack specified." >&2
    usage >&2
    exit 1
fi

STACK="$1"
SETUP_SH="${REPO_ROOT}/distrobox/${STACK}/setup.sh"

if [[ ! -f "${SETUP_SH}" ]]; then
    echo "ERROR: Unknown stack '${STACK}'. No setup found at ${SETUP_SH}." >&2
    usage >&2
    exit 1
fi

CONTAINER="${2:-dev-${STACK}}"

echo "Creating container '${CONTAINER}' with archlinux:latest..."
distrobox create --name "${CONTAINER}" --image archlinux:latest

echo "Running setup for '${STACK}'..."
distrobox enter "${CONTAINER}" -- bash "${SETUP_SH}"

STACK_MARKER_DIR="${HOME}/.local/share/dev-env/containers/${CONTAINER}"
mkdir -p "${STACK_MARKER_DIR}"
echo "${STACK}" > "${STACK_MARKER_DIR}/stack"

echo "Done! Enter with: distrobox enter ${CONTAINER}"
