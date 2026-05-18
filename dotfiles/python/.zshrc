# shellcheck source=/dev/null
source "$HOME/.zshrc_base"

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
_pyenv_load() {
  unset -f pyenv python python3
  eval "$(command pyenv init - zsh)"
}
pyenv()   { _pyenv_load; pyenv   "$@"; }
python()  { _pyenv_load; python  "$@"; }
python3() { _pyenv_load; python3 "$@"; }
