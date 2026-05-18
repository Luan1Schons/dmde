#!/usr/bin/env bash
set -euo pipefail

export STACK="laravel"
# shellcheck source=../lib/base.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/base.sh"

sudo pacman -S --noconfirm --needed php php-fpm composer

NVM_VERSION="v0.39.7"
if [[ ! -d "$HOME/.nvm" ]]; then
    curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh" | bash
fi
