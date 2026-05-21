#!/usr/bin/env bash
set -euo pipefail

DEPENDS=(git)

if ! command -v brew &>/dev/null; then
    # shellcheck disable=SC2312
    NONINTERACTIVE=1 bash -c \
        "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

BREW_BIN="/home/linuxbrew/.linuxbrew/bin"
if [[ -d "${BREW_BIN}" ]]; then
    DROPIN_BODY='# Homebrew
export PATH="/home/linuxbrew/.linuxbrew/bin:$PATH"
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"'

    mkdir -p "${HOME}/.bashrc.d"
    printf '%s\n' "${DROPIN_BODY}" > "${HOME}/.bashrc.d/brew.sh"

    # Write zsh drop-in too (only useful if the user installs the `zsh` extra).
    mkdir -p "${HOME}/.zshrc.d"
    printf '%s\n' "${DROPIN_BODY}" > "${HOME}/.zshrc.d/brew.zsh"
fi
