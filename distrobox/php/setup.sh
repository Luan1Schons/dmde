#!/usr/bin/env bash
set -euo pipefail

export STACK="php"
# shellcheck source=../lib/base.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/base.sh"

sudo pacman -S --noconfirm --needed \
    base-devel autoconf bison re2c \
    libxml2 openssl zlib bzip2 readline \
    libpng libjpeg-turbo libwebp freetype2 libzip \
    oniguruma curl sqlite icu libsodium postgresql-libs tidy

if [[ ! -d "$HOME/.phpenv" ]]; then
    git clone https://github.com/phpenv/phpenv.git "$HOME/.phpenv"
fi

if [[ ! -d "$HOME/.phpenv/plugins/php-build" ]]; then
    git clone https://github.com/php-build/php-build.git \
        "$HOME/.phpenv/plugins/php-build"
fi

export PATH="$HOME/.phpenv/bin:$HOME/.phpenv/shims:$PATH"

PHP_VERSION="${PHP_VERSION:-8.3.21}"

PHP_MAJOR="${PHP_VERSION%%.*}"

# GD e zip usam flags diferentes entre PHP 7.x e 8.x
if [[ "${PHP_MAJOR}" -ge 8 ]]; then
    _GD="--enable-gd=shared --with-jpeg --with-webp --with-freetype"
    _ZIP="--with-zip"
else
    _GD="--with-gd=shared --with-jpeg-dir=/usr --with-webp-dir=/usr --with-freetype-dir=/usr"
    _ZIP="--enable-zip"
fi

PHP_BIN="$HOME/.phpenv/versions/${PHP_VERSION}/bin/php"

if [[ ! -x "${PHP_BIN}" ]]; then
    export PHP_BUILD_CONFIGURE_OPTS="--enable-mbstring --enable-intl ${_ZIP} --with-curl --with-pdo-mysql --with-pdo-sqlite --enable-opcache --with-openssl --with-sodium ${_GD} --with-pdo-pgsql=shared --with-pgsql=shared"
    phpenv install "${PHP_VERSION}"
fi

phpenv global "${PHP_VERSION}"
phpenv rehash

if [[ ! -f "$HOME/.local/bin/composer" ]]; then
    curl -fsSL https://getcomposer.org/installer \
        | "${PHP_BIN}" -- --install-dir="$HOME/.local/bin" --filename=composer
fi
