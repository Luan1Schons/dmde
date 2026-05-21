#!/usr/bin/env bash
set -euo pipefail

export STACK="php74"
_LIB_DIR="$(dirname "${BASH_SOURCE[0]}")/../lib"
# shellcheck source=../lib/base-ubuntu.sh
source "${_LIB_DIR}/base-ubuntu.sh"
# shellcheck source=../lib/php-setup.sh
source "${_LIB_DIR}/php-setup.sh"

_STACK_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sudo add-apt-repository -y ppa:ondrej/php
sudo apt-get update -q
sudo apt-get install -y --no-install-recommends php7.4-cli php7.4-common

_php_install_extensions_from_file "${_STACK_DIR}/extensions" apt
_php_install_composer php7.4
