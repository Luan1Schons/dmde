#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${STACK:-}" ]]; then
    echo "ERROR: STACK env var is not set. Export STACK before sourcing base-ubuntu.sh." >&2
    exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

export DEBIAN_FRONTEND=noninteractive

sudo apt-get update -q
sudo apt-get upgrade -y -q

sudo apt-get install -y --no-install-recommends \
    git curl wget zsh unzip fzf btop ca-certificates gnupg lsb-release \
    software-properties-common

ZSH_PATH="$(command -v zsh 2>/dev/null || true)"
if [[ -n "${ZSH_PATH}" ]]; then
    # distrobox has a compatibility issue with chsh on Ubuntu: it reads the login
    # shell from /etc/passwd and passes it with an internal flag that some zsh
    # versions reject. Keep bash as the distrobox-facing login shell and exec
    # into zsh from .bash_profile instead.
    printf 'if [ -x "%s" ]; then export SHELL="%s"; exec "%s" -l; fi\n' \
        "${ZSH_PATH}" "${ZSH_PATH}" "${ZSH_PATH}" >> "$HOME/.bash_profile"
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
