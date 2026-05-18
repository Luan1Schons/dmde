#!/usr/bin/env bash
set -euo pipefail

export STACK="python"
# shellcheck source=../lib/base.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/base.sh"

sudo pacman -S --noconfirm --needed pyenv python-poetry python-pip
