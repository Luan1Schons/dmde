# shellcheck source=/dev/null
source "$HOME/.zshrc_base"

export PATH="$HOME/.composer/vendor/bin:$PATH"

export NVM_DIR="${XDG_CONFIG_HOME:-$HOME}/.nvm"
_nvm_load() {
  unset -f nvm node npm npx pnpm yarn
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
}
nvm()  { _nvm_load; nvm  "$@"; }
node() { _nvm_load; node "$@"; }
npm()  { _nvm_load; npm  "$@"; }
npx()  { _nvm_load; npx  "$@"; }
