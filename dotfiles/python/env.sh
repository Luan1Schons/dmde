# Shell-agnostic env for the python stack — POSIX, sourced by both .bashrc and .zshrc.

export PYENV_ROOT="$HOME/.pyenv"
[ -d "$PYENV_ROOT/bin" ] && export PATH="$PYENV_ROOT/bin:$PATH"

_pyenv_load() {
    unset -f pyenv python python3 2>/dev/null
    if [ -n "${ZSH_VERSION:-}" ]; then
        eval "$(command pyenv init - zsh)"
    else
        eval "$(command pyenv init - bash)"
    fi
}
pyenv()   { _pyenv_load; pyenv   "$@"; }
python()  { _pyenv_load; python  "$@"; }
python3() { _pyenv_load; python3 "$@"; }
