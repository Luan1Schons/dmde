# shellcheck disable=SC1090,SC1091,SC2250,SC2292,SC2086,SC2312
typeset -g POWERLEVEL9K_INSTANT_PROMPT=quiet

# Enable Powerlevel10k instant prompt. MUST be first — before anything that writes to stdout.
# shellcheck disable=SC2296
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  # shellcheck disable=SC2296
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# PATH
export PATH=$PATH:/usr/local/go/bin
export PATH="$HOME/.local/kitty.app/bin:$PATH"
export PATH="/home/linuxbrew/.linuxbrew/bin:$PATH"
export PATH="/home/linuxbrew/.linuxbrew/sbin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export PATH="$PATH:/$HOME/.yarn/bin"
export PATH="$PATH:/$HOME/.turso"
export PATH=/home/luan/.opencode/bin:$PATH

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Env
export EDITOR=nvim
export VISUAL=nvim
export CAPACITOR_ANDROID_STUDIO_PATH="/opt/android-studio-for-platform/bin/studio"

# NVM — lazy load (carrega só quando node/npm/nvm/npx é chamado)
export NVM_DIR="${XDG_CONFIG_HOME:-$HOME}/.nvm"
_nvm_load() {
  unset -f nvm node npm npx pnpm yarn
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
}
nvm()  { _nvm_load; nvm  "$@"; }
node() { _nvm_load; node "$@"; }
npm()  { _nvm_load; npm  "$@"; }
npx()  { _nvm_load; npx  "$@"; }
pnpm() { _nvm_load; pnpm "$@"; }

# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
plugins=(git npm fzf)

if command -v docker >/dev/null 2>&1; then
  plugins+=(docker)
fi

fpath=(~/.zsh/completions $fpath)
source $ZSH/oh-my-zsh.sh

# Antigen — apenas plugins externos (OMZ já carregado acima)
source /home/luan/antigen.zsh
antigen bundle supercrabtree/k
antigen bundle zsh-users/zsh-syntax-highlighting
antigen bundle zsh-users/zsh-autosuggestions
antigen bundle zsh-users/zsh-history-substring-search
antigen bundle zsh-users/zsh-docker
antigen bundle greymd/docker-zsh-completion
antigen bundle wfxr/forgit
antigen bundle djui/alias-tips
antigen bundle hcgraf/zsh-sudo
antigen bundle rupa/z
antigen bundle zsh-users/zsh-completions
antigen bundle lukechilds/zsh-better-npm-completion
antigen theme romkatv/powerlevel10k
antigen apply

# pyenv — lazy load
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
_pyenv_load() {
  unset -f pyenv python python3
  eval "$(command pyenv init - zsh)"
}
pyenv()   { _pyenv_load; pyenv   "$@"; }
python()  { _pyenv_load; python  "$@"; }
python3() { _pyenv_load; python3 "$@"; }

# Aliases
alias docker-stop-all="docker stop \$(docker ps -a -q)"
alias docker-rm-all="docker rm \$(docker ps -aq)"
alias docker-clean="docker system prune -af --volumes"
alias docker-logs="docker logs -f"
alias docker-ps="docker ps --format 'table {{.Names}}\t{{.Status}}\t{{.Image}}'"
alias docker-inspect="docker inspect"
alias dkup="docker compose up"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# fzf
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh


unalias grc 2>/dev/null
source ~/.antigen/bundles/unixorn/warhol.plugin.zsh/warhol.plugin.zsh

# p10k config
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Drop-in shell configs (added by extras via install.sh)
for __zshrc_d in "${HOME}/.zshrc.d/"*.zsh; do
    [[ -f "${__zshrc_d}" ]] && source "${__zshrc_d}"
done
unset __zshrc_d
