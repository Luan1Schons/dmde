# shellcheck source=/dev/null
source "$HOME/.zshrc_base"

_STACK_DIR="$(dirname "$(readlink -f "${(%):-%x}")")"
# shellcheck source=env.sh
[[ -f "${_STACK_DIR}/env.sh" ]] && source "${_STACK_DIR}/env.sh"
unset _STACK_DIR
