#!/usr/bin/env bash
set -euo pipefail

DEPENDS=()

if ! command -v brew &>/dev/null; then
    # shellcheck disable=SC2312
    NONINTERACTIVE=1 bash -c \
        "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

BREW_BIN="/home/linuxbrew/.linuxbrew/bin"
if [[ -d "${BREW_BIN}" ]] && ! grep -q 'linuxbrew' "${HOME}/.zshrc_base" 2>/dev/null; then
    {
        echo ""
        echo "# Homebrew"
        echo "export PATH=\"${BREW_BIN}:\$PATH\""
        # shellcheck disable=SC2016
        echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"'
    } >> "${HOME}/.zshrc_base"
fi
