#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    echo "Usage: $0 <container> <extra> [extra2 ...]"
    echo "       $0 list"
    echo ""
    echo "Run '$0 list' to see all available extras."
    echo "Tip: container name can omit the 'dev-' prefix (e.g. 'python' resolves to 'dev-python')"
}

_find_extra_script() {
    find "${REPO_ROOT}/extras" -mindepth 3 -maxdepth 3 -type f -name "install.sh" \
        -path "*/${1}/install.sh" | head -1
}

list_extras() {
    echo "Available extras:"
    local extra_dir name script deps_line deps_str DEPENDS
    while IFS= read -r extra_dir; do
        name="$(basename "${extra_dir}")"
        script="${extra_dir}/install.sh"
        deps_str=""
        if [[ -f "${script}" ]]; then
            deps_line="$(grep '^DEPENDS=' "${script}" | head -1)"
            if [[ -n "${deps_line}" ]]; then
                DEPENDS=()
                # shellcheck disable=SC2154
                eval "${deps_line}"
                if [[ "${#DEPENDS[@]}" -gt 0 && -n "${DEPENDS[0]:-}" ]]; then
                    deps_str="  (depends: ${DEPENDS[*]})"
                fi
            fi
        fi
        printf "  %-15s%s\n" "${name}" "${deps_str}"
    done < <(find "${REPO_ROOT}/extras" -mindepth 2 -maxdepth 2 -type d | sort)
}

if [[ $# -eq 0 ]]; then
    echo "ERROR: Missing arguments." >&2
    usage >&2
    exit 1
fi

if [[ "$1" == "list" ]]; then
    list_extras
    exit 0
fi

if [[ $# -lt 2 ]]; then
    echo "ERROR: Missing arguments." >&2
    usage >&2
    exit 1
fi

CONTAINER="$1"
shift
EXTRAS=("$@")

# Auto-resolve dev- prefix if the bare name is not found as a complete token
_dl="$(distrobox list 2>/dev/null)"
if ! printf '%s\n' "${_dl}" | grep -qE "(^|[[:space:]])${CONTAINER}([[:space:]]|$)"; then
    if printf '%s\n' "${_dl}" | grep -qE "(^|[[:space:]])dev-${CONTAINER}([[:space:]]|$)"; then
        CONTAINER="dev-${CONTAINER}"
    else
        echo "ERROR: Container '${CONTAINER}' not found. Run: distrobox list" >&2
        exit 1
    fi
fi
unset _dl

for EXTRA in "${EXTRAS[@]}"; do
    EXTRA_SCRIPT="$(_find_extra_script "${EXTRA}")"
    if [[ -z "${EXTRA_SCRIPT}" ]]; then
        echo "ERROR: Unknown extra '${EXTRA}'. Run: $0 list" >&2
        usage >&2
        exit 1
    fi
done

MARKER_DIR="${HOME}/.local/share/dev-env/extras/${CONTAINER}"

mark_installed() {
    mkdir -p "${MARKER_DIR}"
    touch "${MARKER_DIR}/$1"
}

install_extra() {
    local name="$1"
    local script
    script="$(_find_extra_script "${name}")"
    local marker="${MARKER_DIR}/${name}"

    if [[ -f "${marker}" ]]; then
        echo "  [${name}] already installed, skipping."
        return 0
    fi

    if [[ -z "${script}" ]]; then
        echo "ERROR: Dependency '${name}' has no install script." >&2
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
    local stack=""
    local stack_file="${HOME}/.local/share/dev-env/containers/${CONTAINER}/stack"
    if [[ -f "${stack_file}" ]]; then
        stack="$(cat "${stack_file}")"
    else
        stack="${CONTAINER#dev-}"
    fi
    distrobox enter "${CONTAINER}" -- env "STACK=${stack}" bash "${script}"
    mark_installed "${name}"
    echo "  [${name}] done."
}

for EXTRA in "${EXTRAS[@]}"; do
    install_extra "${EXTRA}"
done
