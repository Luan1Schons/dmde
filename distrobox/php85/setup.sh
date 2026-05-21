#!/usr/bin/env bash
set -euo pipefail

export STACK="php85"
_LIB_DIR="$(dirname "${BASH_SOURCE[0]}")/../lib"
# shellcheck source=../lib/base.sh
source "${_LIB_DIR}/base.sh"
# shellcheck source=../lib/php-setup.sh
source "${_LIB_DIR}/php-setup.sh"

_STACK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo pacman -S --noconfirm --needed php

_php_install_extensions_from_file "${_STACK_DIR}/extensions" pacman
_php_install_composer php
