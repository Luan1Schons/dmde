#!/usr/bin/env bash
set -euo pipefail

DEPENDS=(git neovim)

if [[ -z "${STACK:-}" ]]; then
    echo "ERROR: STACK env var is not set." >&2
    exit 1
fi

sudo pacman -S --noconfirm --needed base-devel

SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
REPO_ROOT="$(cd "$(dirname "${SCRIPT_PATH}")/../../.." && pwd)"
STACK_DIR="${REPO_ROOT}/dotfiles/astronvim/stacks/${STACK}"

if [[ ! -d "${STACK_DIR}" ]]; then
    echo "ERROR: No AstroNvim config for stack '${STACK}'. Expected: ${STACK_DIR}" >&2
    exit 1
fi

BASE_DIR="${REPO_ROOT}/dotfiles/astronvim/base"
NVIM_CONFIG="${HOME}/.config/nvim-${STACK}"

mkdir -p "${NVIM_CONFIG}/lua"

ln -sf "${BASE_DIR}/init.lua"           "${NVIM_CONFIG}/init.lua"
ln -sf "${BASE_DIR}/lua/lazy_setup.lua" "${NVIM_CONFIG}/lua/lazy_setup.lua"
ln -sf "${BASE_DIR}/lua/plugins"        "${NVIM_CONFIG}/lua/plugins"
ln -sf "${STACK_DIR}/community.lua"     "${NVIM_CONFIG}/lua/community.lua"
ln -sf "${STACK_DIR}/stack_plugins"     "${NVIM_CONFIG}/lua/stack_plugins"

DROPIN_BODY="$(printf 'export NVIM_APPNAME="nvim-%s"\n' "${STACK}")"

mkdir -p "${HOME}/.bashrc.d"
printf '%s' "${DROPIN_BODY}" > "${HOME}/.bashrc.d/astronvim.sh"

mkdir -p "${HOME}/.zshrc.d"
printf '%s' "${DROPIN_BODY}" > "${HOME}/.zshrc.d/astronvim.zsh"

echo "AstroNvim configured for stack '${STACK}'. Open nvim to install plugins."
