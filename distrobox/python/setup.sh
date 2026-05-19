#!/usr/bin/env bash
set -euo pipefail

export STACK="python"
# shellcheck source=../lib/base.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/base.sh"

sudo pacman -S --noconfirm --needed \
    pyenv python-poetry python-pip \
    base-devel openssl zlib bzip2 readline sqlite xz libffi

export PYENV_ROOT="$HOME/.pyenv"
export PATH="$PYENV_ROOT/bin:$PYENV_ROOT/shims:$PATH"

PYTHON_VERSION="${PYTHON_VERSION:-3.12.10}"

if ! pyenv versions 2>/dev/null | grep -qF "${PYTHON_VERSION}"; then
    pyenv install "${PYTHON_VERSION}"
fi

pyenv global "${PYTHON_VERSION}"
pyenv rehash
