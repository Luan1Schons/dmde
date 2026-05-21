#!/usr/bin/env bash
# Shared helpers for PHP stack setup scripts.
# Source this AFTER base.sh / base-ubuntu.sh.

# Install every package listed in the given extensions file (one per line,
# `#` comments allowed). No-op if the file is missing or empty.
#   $1 = path to the extensions file
#   $2 = package manager: "apt" or "pacman"
_php_install_extensions_from_file() {
    local _file="$1"
    local _mgr="$2"

    [[ -f "${_file}" ]] || return 0

    local _exts
    mapfile -t _exts < <(grep -v '^\s*#' "${_file}" | grep -v '^\s*$')
    [[ "${#_exts[@]}" -gt 0 ]] || return 0

    case "${_mgr}" in
        apt)    sudo apt-get install -y --no-install-recommends "${_exts[@]}" ;;
        pacman) sudo pacman -S --noconfirm --needed "${_exts[@]}" ;;
        *)
            echo "ERROR: php-setup.sh: unknown package manager '${_mgr}'" >&2
            return 1
            ;;
    esac
}

# Install Composer into ~/.local/bin using the given PHP binary.
# Skipped if Composer is already present.
#   $1 = PHP binary name (e.g. php8.4, php83, php)
_php_install_composer() {
    local _bin="$1"
    [[ -f "$HOME/.local/bin/composer" ]] && return 0
    curl -fsSL https://getcomposer.org/installer \
        | "${_bin}" -- --install-dir="$HOME/.local/bin" --filename=composer
}
