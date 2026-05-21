# Shell-agnostic env for the laravel stack — POSIX, sourced by both .bashrc and .zshrc.

export PATH="$HOME/.composer/vendor/bin:$PATH"

# NVM — lazy load (only when node/npm/npx/yarn/pnpm is invoked)
export NVM_DIR="${XDG_CONFIG_HOME:-$HOME}/.nvm"
_nvm_load() {
    unset -f nvm node npm npx pnpm yarn 2>/dev/null
    [ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"
}
nvm()  { _nvm_load; nvm  "$@"; }
node() { _nvm_load; node "$@"; }
npm()  { _nvm_load; npm  "$@"; }
npx()  { _nvm_load; npx  "$@"; }
pnpm() { _nvm_load; pnpm "$@"; }
yarn() { _nvm_load; yarn "$@"; }
