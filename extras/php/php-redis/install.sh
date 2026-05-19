#!/usr/bin/env bash
set -euo pipefail

DEPENDS=()

sudo pacman -S --noconfirm --needed libmemcached zstd

export PATH="$HOME/.phpenv/bin:$HOME/.phpenv/shims:$PATH"

pecl install redis
pecl install memcached

PHP_INI_SCAN="$(php -r 'echo PHP_CONFIG_FILE_SCAN_DIR;' 2>/dev/null || echo "")"
if [[ -z "${PHP_INI_SCAN}" ]]; then
    echo "ERROR: Could not determine PHP scan dir. Is phpenv set up?" >&2
    exit 1
fi

mkdir -p "${PHP_INI_SCAN}"
echo "extension=redis"     > "${PHP_INI_SCAN}/redis.ini"
echo "extension=memcached" > "${PHP_INI_SCAN}/memcached.ini"
echo "Redis and Memcached extensions enabled."
