#!/usr/bin/env bash
set -euo pipefail

# Remove the bash → zsh exec block from .bash_profile.
PROFILE="$HOME/.bash_profile"
if [[ -f "${PROFILE}" ]]; then
    # Delete inclusive between marker lines.
    sed -i.bak '/# >>> dmde:zsh-exec >>>/,/# <<< dmde:zsh-exec <<</d' "${PROFILE}"
    rm -f "${PROFILE}.bak"
fi

# Remove the symlinks we set up.
rm -f "$HOME/.zshrc" "$HOME/.zshrc_base"
rm -f "$HOME/.zsh/completions/_dmde"
rmdir "$HOME/.zsh/completions" 2>/dev/null || true
rmdir "$HOME/.zsh" 2>/dev/null || true

# Leave the zsh package and ~/.oh-my-zsh alone — they may have been
# installed manually before, and removal is heavy-handed for an uninstall.
echo "zsh shell config removed. The zsh binary and ~/.oh-my-zsh are kept."
