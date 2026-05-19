#!/usr/bin/env bash
set -euo pipefail

export STACK="php"
# shellcheck source=../lib/base.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/base.sh"

sudo pacman -S --noconfirm --needed \
    base-devel autoconf bison re2c \
    libxml2 openssl zlib bzip2 readline \
    libpng libjpeg-turbo libwebp freetype2 libzip \
    oniguruma curl sqlite icu libsodium postgresql-libs

if [[ ! -d "$HOME/.phpenv" ]]; then
    git clone https://github.com/phpenv/phpenv.git "$HOME/.phpenv"
fi

if [[ ! -d "$HOME/.phpenv/plugins/php-build" ]]; then
    git clone https://github.com/php-build/php-build.git \
        "$HOME/.phpenv/plugins/php-build"
fi

export PATH="$HOME/.phpenv/bin:$HOME/.phpenv/shims:$PATH"

PHP_VERSION="${PHP_VERSION:-8.3.21}"

if ! phpenv versions 2>/dev/null | grep -qF "${PHP_VERSION}"; then
    PHP_BUILD_CONFIGURE_OPTS="\
        --enable-mbstring \
        --enable-intl \
        --with-zip \
        --with-curl \
        --with-pdo-mysql \
        --with-pdo-sqlite \
        --enable-opcache \
        --with-openssl \
        --with-sodium \
        --enable-gd=shared \
        --with-jpeg \
        --with-webp \
        --with-freetype \
        --with-pdo-pgsql=shared \
        --with-pgsql=shared" \
        phpenv install "${PHP_VERSION}"
fi

phpenv global "${PHP_VERSION}"
phpenv rehash

if [[ ! -f "$HOME/.local/bin/composer" ]]; then
    curl -fsSL https://getcomposer.org/installer \
        | php -- --install-dir="$HOME/.local/bin" --filename=composer
fi
