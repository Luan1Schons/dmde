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
    echo "Usage: $0 <stack>"
    echo "Available stacks: ${stacks}"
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

CONTAINER="dev-${STACK}"

echo "Creating container '${CONTAINER}' with archlinux:latest..."
distrobox create --name "${CONTAINER}" --image archlinux:latest

echo "Running setup for '${STACK}'..."
distrobox run --name "${CONTAINER}" -- bash "${SETUP_SH}"

echo "Done! Enter with: distrobox enter ${CONTAINER}"
