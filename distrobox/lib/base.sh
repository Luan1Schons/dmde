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

# Login bash sources .bash_profile, not .bashrc directly. Chain to .bashrc
# so `distrobox enter -- bash -l` lands in a configured shell. The `zsh`
# extra prepends its own exec block above this line.
if [[ ! -f "$HOME/.bash_profile" ]]; then
    cat > "$HOME/.bash_profile" << 'EOF'
# Source .bashrc for interactive login shells.
[ -f "$HOME/.bashrc" ] && . "$HOME/.bashrc"
EOF
fi

mkdir -p "$HOME/.local/bin"
ln -sf "$REPO_ROOT/dmde" "$HOME/.local/bin/dmde"
