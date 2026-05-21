#!/usr/bin/env bash
set -euo pipefail

export STACK="php73"
# shellcheck source=../lib/base-ubuntu.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/base-ubuntu.sh"

_STACK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo add-apt-repository -y ppa:ondrej/php
sudo apt-get update -q
sudo apt-get install -y --no-install-recommends php7.3-cli php7.3-common

if [[ -f "${_STACK_DIR}/extensions" ]]; then
    mapfile -t _exts < <(grep -v '^\s*#' "${_STACK_DIR}/extensions" | grep -v '^\s*$')
    [[ "${#_exts[@]}" -gt 0 ]] && sudo apt-get install -y --no-install-recommends "${_exts[@]}"
fi

if [[ ! -f "$HOME/.local/bin/composer" ]]; then
    curl -fsSL https://getcomposer.org/installer \
        | php7.3 -- --install-dir="$HOME/.local/bin" --filename=composer
fi
