#!/usr/bin/env bash
set -euo pipefail

DEPENDS=()

sudo pacman -S --noconfirm --needed neovim
