# AstroNvim Extra Design

## Goal

Add an `astronvim` extra that gives each dev container an isolated, fully-configured Neovim setup using AstroNvim v6. Personal keymaps and shared plugins live in one place in the repo; LSP servers and language-specific plugins are per-stack.

## Architecture

Distrobox containers share `$HOME`, so `~/.config/nvim` is the same across all containers. We solve this with Neovim's `NVIM_APPNAME` feature (v0.9+): each stack gets its own config directory (`~/.config/nvim-laravel/`, `~/.config/nvim-python/`, etc.), and the container's shell sets `NVIM_APPNAME` so `nvim` transparently uses the right one.

Each config directory is composed of symlinks into the repo — shared files point to `dotfiles/astronvim/base/`, stack-specific files point to `dotfiles/astronvim/stacks/<stack>/`. Editing a keymap in the repo instantly reflects in all containers; editing `community.lua` for laravel only affects laravel.

## Tech Stack

- Neovim 0.9+ (`NVIM_APPNAME` support)
- AstroNvim v6 (lazy.nvim-based)
- AstroCommunity language packs
- `DEPENDS=(git neovim)` — existing extras handle prerequisites

## File Structure in Repo

```
dotfiles/astronvim/
├── base/
│   ├── init.lua                     ← bootstraps lazy.nvim; entry point
│   └── lua/
│       ├── lazy_setup.lua           ← wires AstroNvim + community.lua + plugins/ + stack_plugins/
│       └── plugins/
│           ├── astrocore.lua        ← personal keymaps, vim options, autocommands
│           ├── astrolsp.lua         ← shared LSP defaults (formatting, handlers, mappings)
│           └── user.lua             ← shared extra plugins (telescope overrides, etc.)
└── stacks/
    ├── laravel/
    │   ├── community.lua            ← AstroCommunity imports: php, js/ts, blade packs
    │   └── stack_plugins/
    │       └── php.lua              ← plugins not covered by community packs (e.g. blade-nav)
    └── python/
        ├── community.lua            ← AstroCommunity imports: python pack
        └── stack_plugins/           ← empty dir (reserved for future python-specific plugins)
```

## Installed Config per Container

`extras/astronvim/install.sh` creates `~/.config/nvim-<stack>/` as a set of symlinks:

```
~/.config/nvim-<stack>/
├── init.lua           → $REPO_ROOT/dotfiles/astronvim/base/init.lua
└── lua/
    ├── lazy_setup.lua → $REPO_ROOT/dotfiles/astronvim/base/lua/lazy_setup.lua
    ├── plugins/       → $REPO_ROOT/dotfiles/astronvim/base/lua/plugins/
    ├── community.lua  → $REPO_ROOT/dotfiles/astronvim/stacks/<stack>/community.lua
    └── stack_plugins/ → $REPO_ROOT/dotfiles/astronvim/stacks/<stack>/stack_plugins/
```

Shell drop-in written to `~/.zshrc.d/astronvim.zsh`:

```bash
export NVIM_APPNAME="nvim-<stack>"
```

## lazy_setup.lua Wiring

```lua
-- lua/lazy_setup.lua
local config_path = vim.fn.stdpath("config")

require("lazy").setup({
  { import = "lazy_setup" },   -- internal lazy bootstrap
  { import = "community" },    -- stack-specific AstroCommunity packs
  { import = "plugins" },      -- shared base plugins
  (function()                  -- stack_plugins/ only if the dir exists
    local sp = config_path .. "/lua/stack_plugins"
    if vim.fn.isdirectory(sp) == 1 and next(vim.fn.readdir(sp)) ~= nil then
      return { import = "stack_plugins" }
    end
  end)(),
}, {
  lockfile = vim.fn.stdpath("data") .. "/lazy-lock.json",
})
```

## DEPENDS

```bash
DEPENDS=(git neovim)
```

The `git` and `neovim` extras already exist and handle their own installation. The astronvim install script reads `STACK` from environment (exported by the container's `setup.sh` sourcing `base.sh`).

## Adding a New Stack

1. Create `dotfiles/astronvim/stacks/<stack>/community.lua` with the relevant AstroCommunity packs.
2. Create `dotfiles/astronvim/stacks/<stack>/stack_plugins/` (can be empty).
3. Run `dmde install <container> astronvim` — the install script reads `STACK` from env and wires everything up.

## How STACK Reaches the install.sh

`install.sh` (the host-side orchestrator) runs the extra via `distrobox enter $CONTAINER -- bash $script`. The STACK is derivable from the container name: strip the `dev-` prefix (e.g. `dev-laravel` → `laravel`). For custom-named containers (e.g. `my-api` created with `dmde create laravel my-api`), the stack cannot be derived from the name — in that case the host-side `install.sh` must pass it explicitly as an environment variable:

```bash
distrobox enter "$CONTAINER" -- bash -c "STACK=$STACK bash $script"
```

The host-side `install.sh` needs to track which stack a container was created with. This is recorded in a marker file at `~/.local/share/dev-env/containers/<container>/stack` during `dmde create`.

## install.sh Behavior

1. Read `STACK` from environment — error if not set.
2. Verify `dotfiles/astronvim/stacks/$STACK/` exists — error with clear message if the stack has no astronvim config yet.
3. Create `~/.config/nvim-$STACK/lua/` directory.
4. Create each symlink (init.lua, lazy_setup.lua, plugins/, community.lua, stack_plugins/).
5. Write `~/.zshrc.d/astronvim.zsh` with `export NVIM_APPNAME="nvim-$STACK"`.

## Testing

- `extras/astronvim` install.sh is tested via bats with mocked distrobox/pacman.
- Tests verify: symlinks created at correct paths, `astronvim.zsh` drop-in written with correct `NVIM_APPNAME`, error on missing STACK, error on unknown stack.
- Lua config files are not executed in tests — correctness of Lua is verified manually on first `nvim` launch (lazy.nvim shows errors on startup if config is broken).
