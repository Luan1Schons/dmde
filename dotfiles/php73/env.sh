# Shell-agnostic env for the php73 stack — POSIX.
# Host pyenv Python is linked against glibc 2.38+ which is not available in
# Ubuntu 22.04 (glibc 2.35). Strip pyenv from PATH to prevent crashes.

unset PYENV_ROOT
unset -f pyenv python python3 2>/dev/null
PATH="$(printf '%s' "$PATH" | tr ':' '\n' | grep -v '\.pyenv' | tr '\n' ':' | sed 's/:$//')"
export PATH
