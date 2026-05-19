#!/usr/bin/env bash
set -euo pipefail

DEPENDS=()

export PATH="$HOME/.phpenv/bin:$HOME/.phpenv/shims:$PATH"

PHP_INI_SCAN="$(php -r 'echo PHP_CONFIG_FILE_SCAN_DIR;' 2>/dev/null || echo "")"
if [[ -z "${PHP_INI_SCAN}" ]]; then
    echo "ERROR: Could not determine PHP scan dir. Is phpenv set up?" >&2
    exit 1
fi

mkdir -p "${PHP_INI_SCAN}"
printf 'extension=pdo_pgsql\nextension=pgsql\n' > "${PHP_INI_SCAN}/pgsql.ini"
echo "pdo_pgsql and pgsql extensions enabled."
