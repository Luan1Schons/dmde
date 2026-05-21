#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${STACK:-}" ]]; then
    echo "ERROR: STACK env var is not set. Export STACK before sourcing base.sh." >&2
    exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

sudo pacman -Syu --noconfirm

# Bash is the default shell. Anything zsh-related lives in the `zsh` extra.
sudo pacman -S --noconfirm --needed git curl wget unzip fzf btop

ln -sf "$REPO_ROOT/dotfiles/base.bashrc"    "$HOME/.bashrc_base"
ln -sf "$REPO_ROOT/dotfiles/$STACK/.bashrc" "$HOME/.bashrc"
mkdir -p "$HOME/.bashrc.d"

mkdir -p "$HOME/.local/bin"
ln -sf "$REPO_ROOT/dmde" "$HOME/.local/bin/dmde"
