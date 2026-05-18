# AstroNvim Extra Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the `astronvim` extra so each dev container gets an isolated AstroNvim setup — shared personal config (keymaps, plugins) but per-stack language packs and LSP servers — using Neovim's `NVIM_APPNAME` to separate configs under the shared `$HOME`.

**Architecture:** `dotfiles/astronvim/base/` holds the shared Lua config (keymaps, LSP defaults, user plugins) as git-tracked files. `dotfiles/astronvim/stacks/<stack>/` holds per-stack `community.lua` (AstroCommunity language packs) and optional `stack_plugins/`. The `extras/astronvim/install.sh` creates `~/.config/nvim-<stack>/` as a set of symlinks into the repo. The container's `~/.zshrc.d/astronvim.zsh` exports `NVIM_APPNAME=nvim-<stack>` so `nvim` transparently uses the right config. To pass `STACK` into the extra script, `create.sh` records it in `~/.local/share/dev-env/containers/<container>/stack` and `install.sh` reads that file and passes it via `env STACK=<stack>`.

**Tech Stack:** bash, bats-core (tests), Neovim 0.9+ (NVIM_APPNAME), AstroNvim v4 (lazy.nvim), AstroCommunity

---

## File Map

**Create:**
- `dotfiles/astronvim/base/init.lua` — lazy.nvim bootstrap
- `dotfiles/astronvim/base/lua/lazy_setup.lua` — wires AstroNvim + community + plugins + optional stack_plugins
- `dotfiles/astronvim/base/lua/plugins/astrocore.lua` — personal keymaps and vim options
- `dotfiles/astronvim/base/lua/plugins/astrolsp.lua` — shared LSP defaults
- `dotfiles/astronvim/base/lua/plugins/user.lua` — personal extra plugins (empty table, ready to fill)
- `dotfiles/astronvim/stacks/laravel/community.lua` — php, html-css, typescript packs
- `dotfiles/astronvim/stacks/laravel/stack_plugins/php.lua` — blade syntax plugin
- `dotfiles/astronvim/stacks/python/community.lua` — python pack
- `dotfiles/astronvim/stacks/python/stack_plugins/.gitkeep` — keeps dir tracked in git
- `tests/astronvim.bats` — bats tests for extras/astronvim/install.sh

**Modify:**
- `extras/astronvim/install.sh` — full rewrite: symlinks + zshrc.d drop-in (replaces git-clone approach)
- `create.sh` — write stack marker after container creation
- `install.sh` — read stack marker and pass STACK env to extra scripts
- `tests/create.bats` — add temp HOME + stack marker tests
- `tests/install.bats` — add test for STACK env being passed

---

### Task 1: Record stack in create.sh

**Files:**
- Modify: `create.sh`
- Modify: `tests/create.bats`

- [ ] **Step 1: Add HOME to create.bats setup (needed for marker file writes)**

In `tests/create.bats`, replace the `setup()` block with:

```bash
setup() {
    setup_mocks
    add_mock distrobox
    export HOME
    HOME="$(mktemp -d)"
    export REPO_ROOT
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}
```

- [ ] **Step 2: Write failing tests for the stack marker**

Add to the bottom of `tests/create.bats`:

```bash
@test "create.sh: records stack in container marker file" {
    bash "$CREATE_SH" laravel
    [ -f "$HOME/.local/share/dev-env/containers/dev-laravel/stack" ]
    [[ "$(cat "$HOME/.local/share/dev-env/containers/dev-laravel/stack")" == "laravel" ]]
}

@test "create.sh: records stack for custom-named container" {
    bash "$CREATE_SH" laravel my-api
    [ -f "$HOME/.local/share/dev-env/containers/my-api/stack" ]
    [[ "$(cat "$HOME/.local/share/dev-env/containers/my-api/stack")" == "laravel" ]]
}
```

- [ ] **Step 3: Run tests to verify they fail**

```bash
~/.local/bin/bats tests/create.bats
```

Expected: the two new tests FAIL (`no such file or directory`).

- [ ] **Step 4: Implement stack marker write in create.sh**

After `distrobox enter "${CONTAINER}" -- bash "${SETUP_SH}"`, add:

```bash
STACK_MARKER_DIR="${HOME}/.local/share/dev-env/containers/${CONTAINER}"
mkdir -p "${STACK_MARKER_DIR}"
echo "${STACK}" > "${STACK_MARKER_DIR}/stack"
```

Full file after the change (`create.sh` lines 34–41):

```bash
CONTAINER="${2:-dev-${STACK}}"

echo "Creating container '${CONTAINER}' with archlinux:latest..."
distrobox create --name "${CONTAINER}" --image archlinux:latest

echo "Running setup for '${STACK}'..."
distrobox enter "${CONTAINER}" -- bash "${SETUP_SH}"

STACK_MARKER_DIR="${HOME}/.local/share/dev-env/containers/${CONTAINER}"
mkdir -p "${STACK_MARKER_DIR}"
echo "${STACK}" > "${STACK_MARKER_DIR}/stack"

echo "Done! Enter with: distrobox enter ${CONTAINER}"
```

- [ ] **Step 5: Run tests to verify they pass**

```bash
~/.local/bin/bats tests/create.bats
```

Expected: all 8 tests PASS.

- [ ] **Step 6: Commit**

```bash
git add create.sh tests/create.bats
git commit -m "feat: record stack name in container marker file on create"
```

---

### Task 2: Pass STACK env in install.sh

**Files:**
- Modify: `install.sh`
- Modify: `tests/install.bats`

- [ ] **Step 1: Write failing test**

Add to the bottom of `tests/install.bats`:

```bash
@test "install.sh: passes STACK env to extra script when marker exists" {
    mkdir -p "$HOME/.local/share/dev-env/containers/dev-laravel"
    echo "laravel" > "$HOME/.local/share/dev-env/containers/dev-laravel/stack"

    bash "$INSTALL_SH" "dev-laravel" "neovim"
    assert_called_with "STACK=laravel"
}
```

- [ ] **Step 2: Run test to verify it fails**

```bash
~/.local/bin/bats tests/install.bats
```

Expected: new test FAILS (`pattern not found in log`).

- [ ] **Step 3: Update install_extra() in install.sh**

Replace the current `distrobox enter` call inside `install_extra()` (line 114):

```bash
    # was:
    distrobox enter "${CONTAINER}" -- bash "${script}"
```

With:

```bash
    local stack_file="${HOME}/.local/share/dev-env/containers/${CONTAINER}/stack"
    if [[ -f "${stack_file}" ]]; then
        local stack
        stack="$(cat "${stack_file}")"
        distrobox enter "${CONTAINER}" -- env "STACK=${stack}" bash "${script}"
    else
        distrobox enter "${CONTAINER}" -- bash "${script}"
    fi
```

- [ ] **Step 4: Run all tests to verify pass**

```bash
~/.local/bin/bats tests/install.bats
```

Expected: all 10 tests PASS.

- [ ] **Step 5: Commit**

```bash
git add install.sh tests/install.bats
git commit -m "feat: pass STACK env to extra scripts via container marker file"
```

---

### Task 3: AstroNvim base Lua config

**Files:**
- Create: `dotfiles/astronvim/base/init.lua`
- Create: `dotfiles/astronvim/base/lua/lazy_setup.lua`
- Create: `dotfiles/astronvim/base/lua/plugins/astrocore.lua`
- Create: `dotfiles/astronvim/base/lua/plugins/astrolsp.lua`
- Create: `dotfiles/astronvim/base/lua/plugins/user.lua`

No bats tests for Lua files — correctness is verified on first `nvim` launch (lazy.nvim shows errors in a floating window if config is broken).

- [ ] **Step 1: Create directory structure**

```bash
mkdir -p dotfiles/astronvim/base/lua/plugins
```

- [ ] **Step 2: Create init.lua**

`dotfiles/astronvim/base/init.lua`:

```lua
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable",
    lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)
require("lazy_setup")
```

- [ ] **Step 3: Create lazy_setup.lua**

`dotfiles/astronvim/base/lua/lazy_setup.lua`:

```lua
local config_path = vim.fn.stdpath("config")

local specs = {
  {
    "AstroNvim/AstroNvim",
    version = "^4",
    import = "astronvim.plugins",
  },
  { import = "community" },
  { import = "plugins" },
}

local sp_path = config_path .. "/lua/stack_plugins"
if vim.fn.isdirectory(sp_path) == 1 then
  local lua_files = vim.fn.glob(sp_path .. "/*.lua", false, true)
  if #lua_files > 0 then
    table.insert(specs, { import = "stack_plugins" })
  end
end

require("lazy").setup(specs, {
  install = { colorscheme = { "astrodark", "habamax" } },
  ui = { backdrop = 100 },
})
```

- [ ] **Step 4: Create astrocore.lua**

`dotfiles/astronvim/base/lua/plugins/astrocore.lua`:

```lua
return {
  {
    "AstroNvim/astrocore",
    opts = {
      mapleader = " ",
      options = {
        opt = {
          relativenumber = true,
          number = true,
          spell = false,
          signcolumn = "yes",
          wrap = false,
        },
      },
      mappings = {
        n = {
          ["<Leader>bn"] = { "<cmd>tabnew<cr>", desc = "New tab" },
        },
      },
    },
  },
}
```

- [ ] **Step 5: Create astrolsp.lua**

`dotfiles/astronvim/base/lua/plugins/astrolsp.lua`:

```lua
return {
  {
    "AstroNvim/astrolsp",
    opts = {
      features = {
        codelens = true,
        inlay_hints = false,
        semantic_tokens = true,
      },
      formatting = {
        format_on_save = {
          enabled = true,
          allow_filetypes = {},
          ignore_filetypes = {},
        },
        disabled = {},
        timeout_ms = 1000,
      },
      servers = {},
      config = {},
    },
  },
}
```

- [ ] **Step 6: Create user.lua**

`dotfiles/astronvim/base/lua/plugins/user.lua`:

```lua
return {}
```

- [ ] **Step 7: Commit**

```bash
git add dotfiles/astronvim/base/
git commit -m "feat: add AstroNvim base Lua config (shared across all stacks)"
```

---

### Task 4: Laravel stack config

**Files:**
- Create: `dotfiles/astronvim/stacks/laravel/community.lua`
- Create: `dotfiles/astronvim/stacks/laravel/stack_plugins/php.lua`

- [ ] **Step 1: Create directory structure**

```bash
mkdir -p dotfiles/astronvim/stacks/laravel/stack_plugins
```

- [ ] **Step 2: Create laravel community.lua**

`dotfiles/astronvim/stacks/laravel/community.lua`:

```lua
return {
  "AstroNvim/astrocommunity",
  { import = "astrocommunity.pack.php" },
  { import = "astrocommunity.pack.html-css" },
  { import = "astrocommunity.pack.typescript" },
}
```

- [ ] **Step 3: Create laravel stack_plugins/php.lua**

`dotfiles/astronvim/stacks/laravel/stack_plugins/php.lua`:

```lua
return {
  { "jwalton512/vim-blade", ft = "blade" },
}
```

- [ ] **Step 4: Commit**

```bash
git add dotfiles/astronvim/stacks/laravel/
git commit -m "feat: add AstroNvim Laravel stack config (php, html-css, typescript, blade)"
```

---

### Task 5: Python stack config

**Files:**
- Create: `dotfiles/astronvim/stacks/python/community.lua`
- Create: `dotfiles/astronvim/stacks/python/stack_plugins/.gitkeep`

- [ ] **Step 1: Create directory structure**

```bash
mkdir -p dotfiles/astronvim/stacks/python/stack_plugins
```

- [ ] **Step 2: Create python community.lua**

`dotfiles/astronvim/stacks/python/community.lua`:

```lua
return {
  "AstroNvim/astrocommunity",
  { import = "astrocommunity.pack.python" },
}
```

- [ ] **Step 3: Create .gitkeep for stack_plugins**

```bash
touch dotfiles/astronvim/stacks/python/stack_plugins/.gitkeep
```

- [ ] **Step 4: Commit**

```bash
git add dotfiles/astronvim/stacks/python/
git commit -m "feat: add AstroNvim Python stack config"
```

---

### Task 6: Rewrite extras/astronvim/install.sh + tests

**Files:**
- Modify: `extras/astronvim/install.sh`
- Create: `tests/astronvim.bats`

- [ ] **Step 1: Write failing tests**

Create `tests/astronvim.bats`:

```bash
#!/usr/bin/env bats

load helpers/mock

REPO_ROOT="$(cd "$(dirname "$BATS_TEST_FILENAME")/.." && pwd)"
INSTALL_SH="$REPO_ROOT/extras/astronvim/install.sh"

setup() {
    setup_mocks
    export HOME
    HOME="$(mktemp -d)"
    export REPO_ROOT
    export STACK="laravel"

    mkdir -p "$REPO_ROOT/dotfiles/astronvim/base/lua/plugins"
    touch "$REPO_ROOT/dotfiles/astronvim/base/init.lua"
    touch "$REPO_ROOT/dotfiles/astronvim/base/lua/lazy_setup.lua"
    mkdir -p "$REPO_ROOT/dotfiles/astronvim/stacks/laravel/stack_plugins"
    touch "$REPO_ROOT/dotfiles/astronvim/stacks/laravel/community.lua"
}

teardown() {
    teardown_mocks
    rm -rf "$HOME"
}

@test "astronvim/install.sh: exits 1 when STACK not set" {
    unset STACK
    run bash "$INSTALL_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"STACK"* ]]
}

@test "astronvim/install.sh: exits 1 for unknown stack" {
    export STACK="unknown"
    run bash "$INSTALL_SH"
    [ "$status" -eq 1 ]
    [[ "$output" == *"unknown"* ]]
}

@test "astronvim/install.sh: creates nvim config dir for stack" {
    bash "$INSTALL_SH"
    [ -d "$HOME/.config/nvim-laravel" ]
}

@test "astronvim/install.sh: symlinks init.lua from base" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.config/nvim-laravel/init.lua" ]
    [[ "$(readlink "$HOME/.config/nvim-laravel/init.lua")" == "$REPO_ROOT/dotfiles/astronvim/base/init.lua" ]]
}

@test "astronvim/install.sh: symlinks lazy_setup.lua from base" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.config/nvim-laravel/lua/lazy_setup.lua" ]
    [[ "$(readlink "$HOME/.config/nvim-laravel/lua/lazy_setup.lua")" == "$REPO_ROOT/dotfiles/astronvim/base/lua/lazy_setup.lua" ]]
}

@test "astronvim/install.sh: symlinks plugins dir from base" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.config/nvim-laravel/lua/plugins" ]
    [[ "$(readlink "$HOME/.config/nvim-laravel/lua/plugins")" == "$REPO_ROOT/dotfiles/astronvim/base/lua/plugins" ]]
}

@test "astronvim/install.sh: symlinks community.lua from stack" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.config/nvim-laravel/lua/community.lua" ]
    [[ "$(readlink "$HOME/.config/nvim-laravel/lua/community.lua")" == "$REPO_ROOT/dotfiles/astronvim/stacks/laravel/community.lua" ]]
}

@test "astronvim/install.sh: symlinks stack_plugins from stack" {
    bash "$INSTALL_SH"
    [ -L "$HOME/.config/nvim-laravel/lua/stack_plugins" ]
    [[ "$(readlink "$HOME/.config/nvim-laravel/lua/stack_plugins")" == "$REPO_ROOT/dotfiles/astronvim/stacks/laravel/stack_plugins" ]]
}

@test "astronvim/install.sh: writes NVIM_APPNAME to zshrc.d" {
    bash "$INSTALL_SH"
    [ -f "$HOME/.zshrc.d/astronvim.zsh" ]
    grep -q 'NVIM_APPNAME="nvim-laravel"' "$HOME/.zshrc.d/astronvim.zsh"
}
```

- [ ] **Step 2: Run tests to verify they fail**

```bash
~/.local/bin/bats tests/astronvim.bats
```

Expected: most tests FAIL (current install.sh clones from GitHub, doesn't create symlinks).

- [ ] **Step 3: Rewrite extras/astronvim/install.sh**

```bash
#!/usr/bin/env bash
set -euo pipefail

DEPENDS=(git neovim)

if [[ -z "${STACK:-}" ]]; then
    echo "ERROR: STACK env var is not set." >&2
    exit 1
fi

SCRIPT_PATH="$(readlink -f "${BASH_SOURCE[0]}")"
REPO_ROOT="$(cd "$(dirname "${SCRIPT_PATH}")/../.." && pwd)"
STACK_DIR="${REPO_ROOT}/dotfiles/astronvim/stacks/${STACK}"

if [[ ! -d "${STACK_DIR}" ]]; then
    echo "ERROR: No AstroNvim config for stack '${STACK}'. Expected: ${STACK_DIR}" >&2
    exit 1
fi

BASE_DIR="${REPO_ROOT}/dotfiles/astronvim/base"
NVIM_CONFIG="${HOME}/.config/nvim-${STACK}"

mkdir -p "${NVIM_CONFIG}/lua"

ln -sf "${BASE_DIR}/init.lua"           "${NVIM_CONFIG}/init.lua"
ln -sf "${BASE_DIR}/lua/lazy_setup.lua" "${NVIM_CONFIG}/lua/lazy_setup.lua"
ln -sf "${BASE_DIR}/lua/plugins"        "${NVIM_CONFIG}/lua/plugins"
ln -sf "${STACK_DIR}/community.lua"     "${NVIM_CONFIG}/lua/community.lua"
ln -sf "${STACK_DIR}/stack_plugins"     "${NVIM_CONFIG}/lua/stack_plugins"

mkdir -p "${HOME}/.zshrc.d"
printf 'export NVIM_APPNAME="nvim-%s"\n' "${STACK}" > "${HOME}/.zshrc.d/astronvim.zsh"

echo "AstroNvim configured for stack '${STACK}'. Open nvim to install plugins."
```

- [ ] **Step 4: Run tests to verify they pass**

```bash
~/.local/bin/bats tests/astronvim.bats
```

Expected: all 9 tests PASS.

- [ ] **Step 5: Run full test suite to confirm no regressions**

```bash
~/.local/bin/bats tests/base.bats tests/laravel.bats tests/python.bats tests/create.bats tests/install.bats tests/dmde.bats tests/astronvim.bats
```

Expected: all tests PASS.

- [ ] **Step 6: Commit**

```bash
git add extras/astronvim/install.sh tests/astronvim.bats
git commit -m "feat: rewrite astronvim extra to use NVIM_APPNAME + symlinked config"
```
