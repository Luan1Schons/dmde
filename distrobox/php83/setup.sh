#!/usr/bin/env bash
set -euo pipefail

export STACK="php83"
# shellcheck source=../lib/base.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/base.sh"

_STACK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo pacman -S --noconfirm --needed php83

if [[ -f "${_STACK_DIR}/extensions" ]]; then
    mapfile -t _exts < <(grep -v '^\s*#' "${_STACK_DIR}/extensions" | grep -v '^\s*$')
    [[ "${#_exts[@]}" -gt 0 ]] && sudo pacman -S --noconfirm --needed "${_exts[@]}"
fi

if [[ ! -f "$HOME/.local/bin/composer" ]]; then
    curl -fsSL https://getcomposer.org/installer \
        | php83 -- --install-dir="$HOME/.local/bin" --filename=composer
fi
