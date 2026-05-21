# shellcheck source=/dev/null
source "$HOME/.zshrc_base"

# Host pyenv Python is linked against glibc 2.38+ which is not available in
# Ubuntu 22.04 (glibc 2.35). Strip pyenv from PATH to prevent crashes.
unset PYENV_ROOT
(( $+functions[pyenv]   )) && unfunction pyenv   2>/dev/null
(( $+functions[python]  )) && unfunction python  2>/dev/null
(( $+functions[python3] )) && unfunction python3 2>/dev/null
export PATH="$(printf '%s' "$PATH" | tr ':' '\n' | grep -v '\.pyenv' | tr '\n' ':' | sed 's/:$//')"

export PATH="$HOME/.local/bin:$PATH"
