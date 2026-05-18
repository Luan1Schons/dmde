#!/usr/bin/env bash
set -euo pipefail

DEPENDS=(git neovim)

NVIM_CONFIG="${HOME}/.config/nvim"

if [[ -d "${NVIM_CONFIG}" ]]; then
    echo "WARNING: ${NVIM_CONFIG} already exists. Backing up to ${NVIM_CONFIG}.bak"
    mv "${NVIM_CONFIG}" "${NVIM_CONFIG}.bak"
fi

git clone --depth 1 https://github.com/AstroNvim/template "${NVIM_CONFIG}"
rm -rf "${NVIM_CONFIG}/.git"

echo "AstroNvim installed. Open nvim to complete plugin setup."
