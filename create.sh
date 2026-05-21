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

_cleanup_stale_tracking() {
    local container="$1"
    local extras_dir="${HOME}/.local/share/dev-env/extras/${container}"
    [[ -d "${extras_dir}" ]] || return 0
    local extra_marker extra_name other_dir other_container other_has_it
    for extra_marker in "${extras_dir}"/*; do
        [[ -f "${extra_marker}" ]] || continue
        extra_name="$(basename "${extra_marker}")"
        other_has_it=false
        for other_dir in "${HOME}/.local/share/dev-env/extras"/*/; do
            [[ -d "${other_dir}" ]] || continue
            other_container="$(basename "${other_dir}")"
            [[ "${other_container}" == "${container}" ]] && continue
            if [[ -f "${other_dir}/${extra_name}" ]]; then
                other_has_it=true
                break
            fi
        done
        if [[ "${other_has_it}" == false ]]; then
            rm -f "${HOME}/.bashrc.d/${extra_name}.sh"
            rm -f "${HOME}/.zshrc.d/${extra_name}.zsh"
        fi
    done
    rm -rf "${extras_dir}"
}

_cleanup_stale_tracking "${CONTAINER}"

declare -A _STACK_IMAGE=(
    ["php73"]="ubuntu:22.04"
    ["php74"]="ubuntu:22.04"
    ["php84"]="ubuntu:22.04"
)
IMAGE="${_STACK_IMAGE["${STACK}"]:-archlinux:latest}"

echo "Creating container '${CONTAINER}' with ${IMAGE}..."
distrobox create --name "${CONTAINER}" --image "${IMAGE}"

echo "Running setup for '${STACK}'..."
distrobox enter "${CONTAINER}" -- bash "${SETUP_SH}"

STACK_MARKER_DIR="${HOME}/.local/share/dev-env/containers/${CONTAINER}"
mkdir -p "${STACK_MARKER_DIR}"
echo "${STACK}" > "${STACK_MARKER_DIR}/stack"

echo "Done! Enter with: distrobox enter ${CONTAINER}"
