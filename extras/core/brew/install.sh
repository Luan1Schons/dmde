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
    mkdir -p "${HOME}/.zshrc.d"
    cat > "${HOME}/.zshrc.d/brew.zsh" << 'EOF'
# Homebrew
export PATH="/home/linuxbrew/.linuxbrew/bin:$PATH"
eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
EOF
fi
