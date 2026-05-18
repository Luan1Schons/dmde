#!/usr/bin/env bash
set -euo pipefail

DEPENDS=()

pacman -S --noconfirm --needed neovim
