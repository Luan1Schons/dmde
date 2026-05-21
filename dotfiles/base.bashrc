# ~/.bashrc_base — shared base config for bash, sourced by every per-stack .bashrc

# Non-interactive shells skip the rest (keep just env vars)
case $- in
    *i*) ;;
      *) return ;;
esac

# History
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend

# Useful shell behavior
shopt -s checkwinsize
shopt -s globstar 2>/dev/null

# PATH
export PATH="$HOME/.local/bin:$PATH"

# Editor
export EDITOR=nvim
export VISUAL=nvim

# Simple prompt with cwd + git branch
_bash_git_branch() {
    local b
    b="$(git symbolic-ref --short HEAD 2>/dev/null)" || return
    printf ' (%s)' "$b"
}
PS1='\[\e[36m\]\u@\h\[\e[0m\] \[\e[33m\]\w\[\e[35m\]$(_bash_git_branch)\[\e[0m\] \$ '

# fzf keybindings (if installed)
[ -f /usr/share/fzf/key-bindings.bash ] && source /usr/share/fzf/key-bindings.bash
[ -f /usr/share/fzf/completion.bash ]   && source /usr/share/fzf/completion.bash
[ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && source /usr/share/doc/fzf/examples/key-bindings.bash

# Drop-ins (extras append here)
if [ -d "$HOME/.bashrc.d" ]; then
    for __bashrc_d in "$HOME/.bashrc.d/"*.sh; do
        # shellcheck source=/dev/null
        [ -r "$__bashrc_d" ] && . "$__bashrc_d"
    done
    unset __bashrc_d
fi
