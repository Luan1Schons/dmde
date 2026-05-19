#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${STACK:-}" ]]; then
    echo "ERROR: STACK env var is not set. Export STACK before sourcing base.sh." >&2
    exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

sudo pacman -Syu --noconfirm

sudo pacman -S --noconfirm --needed git curl wget zsh unzip fzf btop

ZSH_PATH="$(command -v zsh 2>/dev/null || true)"
if [[ -n "${ZSH_PATH}" ]]; then
    grep -qxF "${ZSH_PATH}" /etc/shells 2>/dev/null || echo "${ZSH_PATH}" | sudo tee -a /etc/shells > /dev/null
    sudo chsh -s "${ZSH_PATH}" "$USER"
fi

if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

if [[ ! -f "$HOME/antigen.zsh" ]]; then
    curl -fsSL \
        https://raw.githubusercontent.com/zsh-users/antigen/master/bin/antigen.zsh \
        -o "$HOME/antigen.zsh"
fi

ln -sf "$REPO_ROOT/dotfiles/base.zshrc"    "$HOME/.zshrc_base"
ln -sf "$REPO_ROOT/dotfiles/$STACK/.zshrc" "$HOME/.zshrc"
mkdir -p "$HOME/.zshrc.d"

mkdir -p "$HOME/.local/bin"
ln -sf "$REPO_ROOT/dmde" "$HOME/.local/bin/dmde"
mkdir -p "$HOME/.zsh/completions"
ln -sf "$REPO_ROOT/dotfiles/zsh/_dmde" "$HOME/.zsh/completions/_dmde"
