# shellcheck source=/dev/null
. "$HOME/.bashrc_base"

_STACK_DIR="$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")"
# shellcheck source=env.sh
[ -f "${_STACK_DIR}/env.sh" ] && . "${_STACK_DIR}/env.sh"
unset _STACK_DIR
