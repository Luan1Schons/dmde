# Distrobox Dev Environment Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a reproducible Distrobox development environment system with Arch-based containers, shared zsh base, per-stack setups, and an extensible extras system with dependency resolution.

**Architecture:** `create.sh` creates named Distrobox Arch containers and runs each stack's `setup.sh` inside them. All setup scripts source a shared `distrobox/lib/base.sh` that installs zsh, oh-my-zsh, antigen, and symlinks dotfiles. `install.sh` installs optional extras into existing containers, reading `DEPENDS=()` declarations from each extra script and resolving them recursively before installing.

**Tech Stack:** Bash 5, Distrobox, Arch Linux (`archlinux:latest`), Zsh, Oh-My-Zsh, Antigen, Powerlevel10k, bats-core (tests), shellcheck (linting)

---

## File Map

| File | Action | Responsibility |
|------|--------|----------------|
| `create.sh` | Create | Entry point: validate args, create container, run setup |
| `install.sh` | Create | Entry point: resolve deps, run extras inside container |
| `distrobox/lib/base.sh` | Create | Shared base: packages, zsh, antigen, dotfile symlinks |
| `distrobox/laravel/setup.sh` | Overwrite | Laravel stack: PHP, Composer, nvm |
| `distrobox/python/setup.sh` | Overwrite | Python stack: pyenv, poetry |
| `dotfiles/base.zshrc` | Create | Base zsh config (migrated from oh-my-zsh/.zshrc) |
| `dotfiles/laravel/.zshrc` | Create | Laravel zsh: source base + PHP/Composer paths |
| `dotfiles/python/.zshrc` | Create | Python zsh: source base + pyenv |
| `extras/brew/install.sh` | Create | Install Homebrew (no deps) |
| `extras/neovim/install.sh` | Create | Install neovim via pacman (no deps) |
| `extras/astronvim/install.sh` | Create | Clone AstroNvim template (DEPENDS: neovim) |
| `extras/lazyvim/install.sh` | Create | Clone LazyVim starter (DEPENDS: neovim) |
| `tests/helpers/mock.bash` | Create | Shared bats mock helpers |
| `tests/base.bats` | Create | Tests for base.sh |
| `tests/create.bats` | Create | Tests for create.sh |
| `tests/install.bats` | Create | Tests for install.sh dep resolution |
| `.shellcheckrc` | Create | Shellcheck config |

---

### Task 1: Test infrastructure + project scaffold

**Files:**
- Create: `.shellcheckrc`
- Create: `tests/helpers/mock.bash`

- [ ] **Step 1: Install bats-core and shellcheck on the host**

```bash
yay -S bats-core shellcheck
```

Verify: `bats --version && shellcheck --version`

- [ ] **Step 2: Create `.shellcheckrc`**

```ini
shell=bash
enable=all
disable=SC2034
```

- [ ] **Step 3: Create `tests/helpers/mock.bash`**

```bash
mkdir -p tests/helpers
```

`tests/helpers/mock.bash`:
```bash
#!/usr/bin/env bash
# Shared bats helpers for mocking shell commands via PATH injection.

MOCK_BIN=""

setup_mocks() {
    MOCK_BIN="$(mktemp -d)"
    export PATH="$MOCK_BIN:$PATH"
    export MOCK_CALLS_LOG="$MOCK_BIN/calls.log"
    touch "$MOCK_CALLS_LOG"
}

teardown_mocks() {
    [[ -n "$MOCK_BIN" ]] && rm -rf "$MOCK_BIN"
}

# add_mock <name> [exit_code] [stdout_output]
add_mock() {
    local name="$1"
    local exit_code="${2:-0}"
    local out="${3:-}"
    cat > "$MOCK_BIN/$name" << EOF
#!/usr/bin/env bash
echo "$name \$*" >> "\$MOCK_CALLS_LOG"
[[ -n "$out" ]] && echo "$out"
exit $exit_code
EOF
    chmod +x "$MOCK_BIN/$name"
}

assert_called_with() {
    local pattern="$1"
    grep -q "$pattern" "$MOCK_CALLS_LOG"
}
```

- [ ] **Step 4: Verify shellcheck on a trivial script**

```bash
echo '#!/usr/bin/env bash' > /tmp/_sc_test.sh
shellcheck /tmp/_sc_test.sh
echo "shellcheck OK"
```

Expected: `shellcheck OK`

- [ ] **Step 5: Commit**

```bash
git add .shellcheckrc tests/helpers/mock.bash
git commit -m "chore: add test infrastructure (bats-core, shellcheck, mock helpers)"
```

---

### Task 2: Migrate dotfiles to new structure

**Files:**
- Create: `dotfiles/base.zshrc`
- Create: `dotfiles/laravel/.zshrc`
- Create: `dotfiles/python/.zshrc`

- [ ] **Step 1: Copy existing `.zshrc` as `base.zshrc`**

```bash
cp dotfiles/oh-my-zsh/.zshrc dotfiles/base.zshrc
```

The existing file is already a complete base config (p10k, antigen, plugins, docker aliases). No edits needed.

- [ ] **Step 2: Verify base.zshrc passes shellcheck**

```bash
shellcheck -s bash dotfiles/base.zshrc
```

Fix any warnings before continuing.

- [ ] **Step 3: Create `dotfiles/laravel/.zshrc`**

```bash
mkdir -p dotfiles/laravel
```

`dotfiles/laravel/.zshrc`:
```bash
# shellcheck source=/dev/null
source "$HOME/.zshrc_base"

export PATH="$HOME/.composer/vendor/bin:$PATH"

export NVM_DIR="${XDG_CONFIG_HOME:-$HOME}/.nvm"
_nvm_load() {
  unset -f nvm node npm npx pnpm yarn
  [ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
}
nvm()  { _nvm_load; nvm  "$@"; }
node() { _nvm_load; node "$@"; }
npm()  { _nvm_load; npm  "$@"; }
npx()  { _nvm_load; npx  "$@"; }
```

- [ ] **Step 4: Create `dotfiles/python/.zshrc`**

```bash
mkdir -p dotfiles/python
```

`dotfiles/python/.zshrc`:
```bash
# shellcheck source=/dev/null
source "$HOME/.zshrc_base"

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
_pyenv_load() {
  unset -f pyenv python python3
  eval "$(command pyenv init - zsh)"
}
pyenv()   { _pyenv_load; pyenv   "$@"; }
python()  { _pyenv_load; python  "$@"; }
python3() { _pyenv_load; python3 "$@"; }
```

- [ ] **Step 5: Commit**

```bash
git add dotfiles/base.zshrc dotfiles/laravel/.zshrc dotfiles/python/.zshrc
git commit -m "feat: add stack-specific dotfiles with shared base.zshrc"
```

---

### Task 3: `distrobox/lib/base.sh`

**Files:**
- Create: `distrobox/lib/base.sh`
- Create: `tests/base.bats`

- [ ] **Step 1: Write failing tests**

`tests/base.bats`:
```bash
#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
BASE_SH="$REPO_ROOT/distrobox/lib/base.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$HOME/.oh-my-zsh"
    mkdir -p "$REPO_ROOT/dotfiles/laravel"
    touch "$REPO_ROOT/dotfiles/laravel/.zshrc"
    touch "$REPO_ROOT/dotfiles/base.zshrc"

    add_mock pacman
    add_mock curl
    add_mock chsh
    add_mock sh
    add_mock which "0" "/usr/bin/zsh"

    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "base.sh: exits 1 if STACK is not set" {
    unset STACK
    run bash "$BASE_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"STACK"* ]]
}

@test "base.sh: runs pacman -Syu" {
    export STACK="laravel"
    bash "$BASE_SH"
    assert_called_with "pacman -Syu"
}

@test "base.sh: installs base packages including zsh" {
    export STACK="laravel"
    bash "$BASE_SH"
    assert_called_with "pacman -S --noconfirm --needed"
    assert_called_with "zsh"
}

@test "base.sh: calls chsh to set zsh as default shell" {
    export STACK="laravel"
    bash "$BASE_SH"
    assert_called_with "chsh -s"
}

@test "base.sh: creates .zshrc symlink pointing to stack dotfile" {
    export STACK="laravel"
    bash "$BASE_SH"
    [ -L "$HOME/.zshrc" ]
    [[ "$(readlink "$HOME/.zshrc")" == "$REPO_ROOT/dotfiles/laravel/.zshrc" ]]
}

@test "base.sh: creates .zshrc_base symlink pointing to base.zshrc" {
    export STACK="laravel"
    bash "$BASE_SH"
    [ -L "$HOME/.zshrc_base" ]
    [[ "$(readlink "$HOME/.zshrc_base")" == "$REPO_ROOT/dotfiles/base.zshrc" ]]
}
```

- [ ] **Step 2: Run tests to confirm they fail**

```bash
bats tests/base.bats
```

Expected: all tests fail with "No such file or directory".

- [ ] **Step 3: Create `distrobox/lib/`**

```bash
mkdir -p distrobox/lib
```

- [ ] **Step 4: Implement `distrobox/lib/base.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

if [[ -z "${STACK:-}" ]]; then
    echo "ERROR: STACK env var is not set. Export STACK before sourcing base.sh." >&2
    exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

pacman -Syu --noconfirm

pacman -S --noconfirm --needed git curl wget zsh unzip fzf btop

chsh -s "$(which zsh)"

if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
        sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

if [[ ! -f "$HOME/antigen.zsh" ]]; then
    curl -fsSL \
        https://raw.githubusercontent.com/zsh-users/antigen/master/bin/antigen.zsh \
        -o "$HOME/antigen.zsh"
fi

ln -sf "$REPO_ROOT/dotfiles/base.zshrc"    "$HOME/.zshrc_base"
ln -sf "$REPO_ROOT/dotfiles/$STACK/.zshrc" "$HOME/.zshrc"
```

- [ ] **Step 5: Run shellcheck**

```bash
shellcheck distrobox/lib/base.sh
```

Fix any warnings.

- [ ] **Step 6: Run tests**

```bash
bats tests/base.bats
```

Expected: all 6 tests pass.

- [ ] **Step 7: Commit**

```bash
git add distrobox/lib/base.sh tests/base.bats
git commit -m "feat: add distrobox/lib/base.sh with shared shell setup"
```

---

### Task 4: `distrobox/laravel/setup.sh`

**Files:**
- Overwrite: `distrobox/laravel/setup.sh`
- Create: `tests/laravel.bats`

- [ ] **Step 1: Write failing tests**

`tests/laravel.bats`:
```bash
#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
SETUP_SH="$REPO_ROOT/distrobox/laravel/setup.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$HOME/.oh-my-zsh"
    mkdir -p "$REPO_ROOT/dotfiles/laravel"
    touch "$REPO_ROOT/dotfiles/laravel/.zshrc" "$REPO_ROOT/dotfiles/base.zshrc"

    add_mock pacman
    add_mock curl
    add_mock chsh
    add_mock sh
    add_mock which "0" "/usr/bin/zsh"

    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "laravel/setup.sh: exits 0" {
    run bash "$SETUP_SH"
    [ "$status" -eq 0 ]
}

@test "laravel/setup.sh: installs php" {
    bash "$SETUP_SH"
    assert_called_with "php"
}

@test "laravel/setup.sh: installs composer" {
    bash "$SETUP_SH"
    assert_called_with "composer"
}

@test "laravel/setup.sh: installs nvm" {
    bash "$SETUP_SH"
    assert_called_with "nvm"
}
```

- [ ] **Step 2: Run tests to confirm they fail**

```bash
bats tests/laravel.bats
```

- [ ] **Step 3: Implement `distrobox/laravel/setup.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

export STACK="laravel"
# shellcheck source=../lib/base.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/base.sh"

pacman -S --noconfirm --needed php php-fpm composer

NVM_VERSION="v0.39.7"
if [[ ! -d "$HOME/.nvm" ]]; then
    curl -fsSL "https://raw.githubusercontent.com/nvm-sh/nvm/$NVM_VERSION/install.sh" | bash
fi
```

- [ ] **Step 4: Run shellcheck**

```bash
shellcheck distrobox/laravel/setup.sh
```

- [ ] **Step 5: Run tests**

```bash
bats tests/laravel.bats
```

Expected: all 4 tests pass.

- [ ] **Step 6: Commit**

```bash
git add distrobox/laravel/setup.sh tests/laravel.bats
git commit -m "feat: add laravel stack setup (PHP, Composer, nvm)"
```

---

### Task 5: `distrobox/python/setup.sh`

**Files:**
- Overwrite: `distrobox/python/setup.sh`
- Create: `tests/python.bats`

- [ ] **Step 1: Write failing tests**

`tests/python.bats`:
```bash
#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
SETUP_SH="$REPO_ROOT/distrobox/python/setup.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    mkdir -p "$HOME/.oh-my-zsh"
    mkdir -p "$REPO_ROOT/dotfiles/python"
    touch "$REPO_ROOT/dotfiles/python/.zshrc" "$REPO_ROOT/dotfiles/base.zshrc"

    add_mock pacman
    add_mock curl
    add_mock chsh
    add_mock sh
    add_mock which "0" "/usr/bin/zsh"

    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "python/setup.sh: exits 0" {
    run bash "$SETUP_SH"
    [ "$status" -eq 0 ]
}

@test "python/setup.sh: installs pyenv" {
    bash "$SETUP_SH"
    assert_called_with "pyenv"
}

@test "python/setup.sh: installs python-poetry" {
    bash "$SETUP_SH"
    assert_called_with "python-poetry"
}
```

- [ ] **Step 2: Run tests to confirm they fail**

```bash
bats tests/python.bats
```

- [ ] **Step 3: Implement `distrobox/python/setup.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

export STACK="python"
# shellcheck source=../lib/base.sh
source "$(dirname "${BASH_SOURCE[0]}")/../lib/base.sh"

pacman -S --noconfirm --needed pyenv python-poetry python-pip
```

- [ ] **Step 4: Run shellcheck**

```bash
shellcheck distrobox/python/setup.sh
```

- [ ] **Step 5: Run tests**

```bash
bats tests/python.bats
```

Expected: all 3 tests pass.

- [ ] **Step 6: Commit**

```bash
git add distrobox/python/setup.sh tests/python.bats
git commit -m "feat: add python stack setup (pyenv, poetry)"
```

---

### Task 6: `create.sh`

**Files:**
- Create: `create.sh`
- Create: `tests/create.bats`

- [ ] **Step 1: Write failing tests**

`tests/create.bats`:
```bash
#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
CREATE_SH="$REPO_ROOT/create.sh"

setup() {
    setup_mocks
    add_mock distrobox
    export REPO_ROOT
}

teardown() {
    teardown_mocks
}

@test "create.sh: exits 1 with no arguments" {
    run bash "$CREATE_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage"* ]]
}

@test "create.sh: exits 1 for unknown stack" {
    run bash "$CREATE_SH" "notastack"
    [ "$status" -eq 1 ]
    [[ "$output" == *"notastack"* ]]
}

@test "create.sh: calls distrobox create with correct container name and image" {
    bash "$CREATE_SH" laravel
    assert_called_with "distrobox create --name dev-laravel --image archlinux:latest"
}

@test "create.sh: calls distrobox run with setup.sh path" {
    bash "$CREATE_SH" laravel
    assert_called_with "distrobox run --name dev-laravel"
    assert_called_with "distrobox/laravel/setup.sh"
}
```

- [ ] **Step 2: Run tests to confirm they fail**

```bash
bats tests/create.bats
```

Expected: all fail with "No such file or directory".

- [ ] **Step 3: Implement `create.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    echo "Usage: $0 <stack>"
    echo "Available stacks: $(ls "$REPO_ROOT/distrobox" | grep -v lib | tr '\n' ' ')"
}

if [[ $# -eq 0 ]]; then
    echo "ERROR: No stack specified." >&2
    usage >&2
    exit 1
fi

STACK="$1"
SETUP_SH="$REPO_ROOT/distrobox/$STACK/setup.sh"

if [[ ! -f "$SETUP_SH" ]]; then
    echo "ERROR: Unknown stack '$STACK'. No setup found at $SETUP_SH." >&2
    usage >&2
    exit 1
fi

CONTAINER="dev-$STACK"

echo "Creating container '$CONTAINER' with archlinux:latest..."
distrobox create --name "$CONTAINER" --image archlinux:latest

echo "Running setup for '$STACK'..."
distrobox run --name "$CONTAINER" -- bash "$SETUP_SH"

echo "Done! Enter with: distrobox enter $CONTAINER"
```

- [ ] **Step 4: Make executable**

```bash
chmod +x create.sh
```

- [ ] **Step 5: Run shellcheck**

```bash
shellcheck create.sh
```

- [ ] **Step 6: Run tests**

```bash
bats tests/create.bats
```

Expected: all 4 tests pass.

- [ ] **Step 7: Commit**

```bash
git add create.sh tests/create.bats
git commit -m "feat: add create.sh entry point for container creation"
```

---

### Task 7: Extras infrastructure + `extras/brew/install.sh`

**Files:**
- Create: `extras/brew/install.sh`

- [ ] **Step 1: Create extras directories**

```bash
mkdir -p extras/brew extras/neovim extras/astronvim extras/lazyvim
```

- [ ] **Step 2: Create `extras/brew/install.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

DEPENDS=()

if ! command -v brew &>/dev/null; then
    NONINTERACTIVE=1 bash -c \
        "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

BREW_BIN="/home/linuxbrew/.linuxbrew/bin"
if [[ -d "$BREW_BIN" ]] && ! grep -q 'linuxbrew' "$HOME/.zshrc_base" 2>/dev/null; then
    {
        echo ""
        echo "# Homebrew"
        echo "export PATH=\"$BREW_BIN:\$PATH\""
        echo 'eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"'
    } >> "$HOME/.zshrc_base"
fi
```

- [ ] **Step 3: Run shellcheck**

```bash
shellcheck extras/brew/install.sh
```

- [ ] **Step 4: Commit**

```bash
git add extras/brew/install.sh
git commit -m "feat: add extras infrastructure and brew extra"
```

---

### Task 8: `extras/neovim/install.sh`

**Files:**
- Create: `extras/neovim/install.sh`

- [ ] **Step 1: Implement `extras/neovim/install.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

DEPENDS=()

pacman -S --noconfirm --needed neovim
```

- [ ] **Step 2: Run shellcheck**

```bash
shellcheck extras/neovim/install.sh
```

- [ ] **Step 3: Commit**

```bash
git add extras/neovim/install.sh
git commit -m "feat: add neovim extra"
```

---

### Task 9: `extras/astronvim/install.sh`

**Files:**
- Create: `extras/astronvim/install.sh`

- [ ] **Step 1: Implement `extras/astronvim/install.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

DEPENDS=(neovim)

NVIM_CONFIG="$HOME/.config/nvim"

if [[ -d "$NVIM_CONFIG" ]]; then
    echo "WARNING: $NVIM_CONFIG already exists. Backing up to ${NVIM_CONFIG}.bak"
    mv "$NVIM_CONFIG" "${NVIM_CONFIG}.bak"
fi

git clone --depth 1 https://github.com/AstroNvim/template "$NVIM_CONFIG"
rm -rf "$NVIM_CONFIG/.git"

echo "AstroNvim installed. Open nvim to complete plugin setup."
```

- [ ] **Step 2: Run shellcheck**

```bash
shellcheck extras/astronvim/install.sh
```

- [ ] **Step 3: Commit**

```bash
git add extras/astronvim/install.sh
git commit -m "feat: add astronvim extra (depends: neovim)"
```

---

### Task 10: `extras/lazyvim/install.sh`

**Files:**
- Create: `extras/lazyvim/install.sh`

- [ ] **Step 1: Implement `extras/lazyvim/install.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

DEPENDS=(neovim)

NVIM_CONFIG="$HOME/.config/nvim"

if [[ -d "$NVIM_CONFIG" ]]; then
    echo "WARNING: $NVIM_CONFIG already exists. Backing up to ${NVIM_CONFIG}.bak"
    mv "$NVIM_CONFIG" "${NVIM_CONFIG}.bak"
fi

git clone --depth 1 https://github.com/LazyVim/starter "$NVIM_CONFIG"
rm -rf "$NVIM_CONFIG/.git"

echo "LazyVim installed. Open nvim to complete plugin setup."
```

- [ ] **Step 2: Run shellcheck**

```bash
shellcheck extras/lazyvim/install.sh
```

- [ ] **Step 3: Commit**

```bash
git add extras/lazyvim/install.sh
git commit -m "feat: add lazyvim extra (depends: neovim)"
```

---

### Task 11: `install.sh` with dependency resolution

**Files:**
- Create: `install.sh`
- Create: `tests/install.bats`

- [ ] **Step 1: Write failing tests**

`tests/install.bats`:
```bash
#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
INSTALL_SH="$REPO_ROOT/install.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    export REPO_ROOT

    # distrobox mock: 'list' prints known containers, other subcommands log and exit 0
    cat > "$MOCK_BIN/distrobox" << 'EOF'
#!/usr/bin/env bash
echo "distrobox $*" >> "$MOCK_CALLS_LOG"
if [[ "$1" == "list" ]]; then
    echo "dev-laravel"
fi
EOF
    chmod +x "$MOCK_BIN/distrobox"
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "install.sh: exits 1 with no arguments" {
    run bash "$INSTALL_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"Usage"* ]]
}

@test "install.sh: exits 1 when container does not exist" {
    run bash "$INSTALL_SH" "dev-noexist" "brew"
    [ "$status" -eq 1 ]
    [[ "$output" == *"dev-noexist"* ]]
}

@test "install.sh: exits 1 when extra does not exist" {
    run bash "$INSTALL_SH" "dev-laravel" "notanextra"
    [ "$status" -eq 1 ]
    [[ "$output" == *"notanextra"* ]]
}

@test "install.sh: runs brew extra (no deps) via distrobox run" {
    run bash "$INSTALL_SH" "dev-laravel" "brew"
    [ "$status" -eq 0 ]
    assert_called_with "distrobox run --name dev-laravel"
    assert_called_with "extras/brew/install.sh"
}

@test "install.sh: installs neovim dep before astronvim" {
    bash "$INSTALL_SH" "dev-laravel" "astronvim"
    neovim_pos=$(grep -n "extras/neovim/install.sh" "$MOCK_CALLS_LOG" | head -1 | cut -d: -f1)
    astro_pos=$(grep -n "extras/astronvim/install.sh" "$MOCK_CALLS_LOG" | head -1 | cut -d: -f1)
    [ "$neovim_pos" -lt "$astro_pos" ]
}

@test "install.sh: skips dep already marked as installed" {
    MARKER_DIR="$HOME/.local/share/dev-env/extras/dev-laravel"
    mkdir -p "$MARKER_DIR"
    touch "$MARKER_DIR/neovim"

    bash "$INSTALL_SH" "dev-laravel" "astronvim"

    run grep "extras/neovim/install.sh" "$MOCK_CALLS_LOG"
    [ "$status" -ne 0 ]
}
```

- [ ] **Step 2: Run tests to confirm they fail**

```bash
bats tests/install.bats
```

Expected: all fail.

- [ ] **Step 3: Implement `install.sh`**

```bash
#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

usage() {
    echo "Usage: $0 <container> <extra>"
    echo "Available extras: $(ls "$REPO_ROOT/extras" | tr '\n' ' ')"
}

if [[ $# -lt 2 ]]; then
    echo "ERROR: Missing arguments." >&2
    usage >&2
    exit 1
fi

CONTAINER="$1"
EXTRA="$2"

if ! distrobox list 2>/dev/null | grep -q "$CONTAINER"; then
    echo "ERROR: Container '$CONTAINER' not found. Run: distrobox list" >&2
    exit 1
fi

EXTRA_SCRIPT="$REPO_ROOT/extras/$EXTRA/install.sh"
if [[ ! -f "$EXTRA_SCRIPT" ]]; then
    echo "ERROR: Unknown extra '$EXTRA'. No script at $EXTRA_SCRIPT." >&2
    usage >&2
    exit 1
fi

MARKER_DIR="$HOME/.local/share/dev-env/extras/$CONTAINER"

is_installed() { [[ -f "$MARKER_DIR/$1" ]]; }

mark_installed() {
    mkdir -p "$MARKER_DIR"
    touch "$MARKER_DIR/$1"
}

install_extra() {
    local name="$1"
    local script="$REPO_ROOT/extras/$name/install.sh"

    if is_installed "$name"; then
        echo "  [$name] already installed, skipping."
        return 0
    fi

    if [[ ! -f "$script" ]]; then
        echo "ERROR: Dependency '$name' has no install script at $script." >&2
        exit 1
    fi

    local deps=()
    local depends_line
    depends_line="$(grep '^DEPENDS=' "$script" | head -1)"
    if [[ -n "$depends_line" ]]; then
        eval "$depends_line"
        deps=("${DEPENDS[@]}")
    fi

    for dep in "${deps[@]}"; do
        install_extra "$dep"
    done

    echo "Installing '$name' in '$CONTAINER'..."
    distrobox run --name "$CONTAINER" -- bash "$script"
    mark_installed "$name"
    echo "  [$name] done."
}

install_extra "$EXTRA"
```

- [ ] **Step 4: Make executable**

```bash
chmod +x install.sh
```

- [ ] **Step 5: Run shellcheck**

```bash
shellcheck install.sh
```

- [ ] **Step 6: Run tests**

```bash
bats tests/install.bats
```

Expected: all 6 tests pass.

- [ ] **Step 7: Commit**

```bash
git add install.sh tests/install.bats
git commit -m "feat: add install.sh with recursive dep resolution for extras"
```

---

### Task 12: Update README

**Files:**
- Modify: `README.md`

- [ ] **Step 1: Rewrite `README.md`**

```markdown
# distrobox-my-dev-environment

Highly productive development environment with a fast, reproducible setup focused on performance, developer experience, and portability.

## Requirements

- [Distrobox](https://distrobox.it/)
- [Podman](https://podman.io/) or Docker

## Create a container

    ./create.sh <stack>

Available stacks: `laravel`, `python`

    ./create.sh laravel   # dev-laravel: Arch + PHP + Composer + nvm
    ./create.sh python    # dev-python:  Arch + pyenv + poetry

## Enter a container

    distrobox enter dev-laravel

## Install optional extras

    ./install.sh <container> <extra>

| Extra | Depends on | Description |
|-------|-----------|-------------|
| `brew` | — | Homebrew |
| `neovim` | — | Neovim via pacman |
| `astronvim` | `neovim` | AstroNvim config |
| `lazyvim` | `neovim` | LazyVim config |

    ./install.sh dev-laravel brew
    ./install.sh dev-laravel astronvim   # installs neovim first automatically

## Adding a new stack

1. Create `distrobox/<stack>/setup.sh` — export STACK, source base.sh, install tools
2. Create `dotfiles/<stack>/.zshrc` — source ~/.zshrc_base, add stack env vars
3. Run `./create.sh <stack>`

## Adding a new extra

1. Create `extras/<name>/install.sh` — declare `DEPENDS=()`, install tools
2. Run `./install.sh <container> <name>`
```

- [ ] **Step 2: Commit**

```bash
git add README.md
git commit -m "docs: update README with full usage guide"
```
