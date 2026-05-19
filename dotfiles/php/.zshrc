# shellcheck source=/dev/null
source "$HOME/.zshrc_base"

export PHPENV_ROOT="$HOME/.phpenv"
[[ -d $PHPENV_ROOT/bin ]] && export PATH="$PHPENV_ROOT/bin:$PATH"

export PATH="$HOME/.local/bin:$PATH"

_phpenv_load() {
  unset -f phpenv php composer pecl
  eval "$(phpenv init -)"
}
phpenv()   { _phpenv_load; phpenv   "$@"; }
php()      { _phpenv_load; php      "$@"; }
composer() { _phpenv_load; composer "$@"; }
pecl()     { _phpenv_load; pecl     "$@"; }
