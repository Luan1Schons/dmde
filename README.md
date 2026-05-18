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

## Shell config for extras

Extras that modify the shell (PATH, aliases) write to `~/.zshrc.d/<name>.zsh`. These are sourced automatically by `base.zshrc` at startup. To disable an extra's shell config, delete its drop-in file.

## Adding a new stack

1. Create `distrobox/<stack>/setup.sh` — export STACK, source base.sh, install tools
2. Create `dotfiles/<stack>/.zshrc` — source ~/.zshrc_base, add stack env vars
3. Run `./create.sh <stack>`

## Adding a new extra

1. Create `extras/<name>/install.sh` — declare `DEPENDS=()`, install tools
2. Run `./install.sh <container> <name>`
