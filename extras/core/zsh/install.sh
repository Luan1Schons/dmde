#!/usr/bin/env bash
set -euo pipefail

DEPENDS=()

if [[ -z "${STACK:-}" ]]; then
    echo "ERROR: STACK env var is not set." >&2
    exit 1
fi

SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
REPO_ROOT="$(cd "$(dirname "${SCRIPT_PATH}")/../../.." && pwd)"

# Install zsh via the host distro's package manager
if command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --noconfirm --needed zsh
elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get update -q
    sudo apt-get install -y --no-install-recommends zsh
else
    echo "ERROR: no supported package manager (pacman/apt-get) found." >&2
    exit 1
fi

# oh-my-zsh
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# antigen
if [[ ! -f "$HOME/antigen.zsh" ]]; then
    curl -fsSL \
        https://raw.githubusercontent.com/zsh-users/antigen/master/bin/antigen.zsh \
        -o "$HOME/antigen.zsh"
fi

# zsh dotfiles
ln -sf "$REPO_ROOT/dotfiles/base.zshrc"    "$HOME/.zshrc_base"
ln -sf "$REPO_ROOT/dotfiles/$STACK/.zshrc" "$HOME/.zshrc"
mkdir -p "$HOME/.zshrc.d"

# dmde completion
mkdir -p "$HOME/.zsh/completions"
ln -sf "$REPO_ROOT/dotfiles/zsh/_dmde" "$HOME/.zsh/completions/_dmde"

# Hand off bash login sessions to zsh. Prepend the exec block to
# .bash_profile so it runs BEFORE .bashrc is sourced — when zsh is
# available, we exec into it and skip the bash setup entirely.
ZSH_PATH="$(command -v zsh 2>/dev/null)"
PROFILE="$HOME/.bash_profile"
MARKER_BEGIN="# >>> dmde:zsh-exec >>>"
MARKER_END="# <<< dmde:zsh-exec <<<"

if ! grep -qF "${MARKER_BEGIN}" "${PROFILE}" 2>/dev/null; then
    EXISTING=""
    [[ -f "${PROFILE}" ]] && EXISTING="$(cat "${PROFILE}")"
    {
        printf '%s\n' "${MARKER_BEGIN}"
        printf 'if [ -x "%s" ]; then export SHELL="%s"; exec "%s" -l; fi\n' \
            "${ZSH_PATH}" "${ZSH_PATH}" "${ZSH_PATH}"
        printf '%s\n' "${MARKER_END}"
        [[ -n "${EXISTING}" ]] && printf '%s\n' "${EXISTING}"
    } > "${PROFILE}"
fi

echo "zsh installed. Open a new shell (or run 'exec zsh -l') to use it."
