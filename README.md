# distrobox-my-dev-environment

Um ambiente de desenvolvimento pessoal, reproduzível e portátil — construído sobre [Distrobox](https://distrobox.it/) e containers Arch Linux.

## O que é isso?

Quando você trabalha em vários projetos, com stacks diferentes (PHP, Python, Node…), é comum acabar com um sistema cheio de versões conflitantes, configs acumuladas e ferramentas que "funcionam na minha máquina". Este projeto resolve isso isolando cada stack em um container, mas sem abrir mão da experiência de terminal que você já tem no host.

**A ideia não é substituir o Docker.** Docker é para rodar aplicações e serviços — bancos de dados, APIs, filas. Este projeto resolve um problema diferente: o ambiente onde você **programa**. O editor, o terminal, os plugins, as ferramentas de linha de comando — tudo isso vive aqui, isolado por stack e reproduzível em qualquer máquina.

### O que você ganha

- **Reprodutibilidade** — um único comando recria do zero o mesmo ambiente com as mesmas versões, configs e plugins que você usa no dia a dia
- **Isolamento sem fricção** — cada stack tem seu próprio container, mas compartilha o `$HOME` com o host, então seus arquivos, histórico de shell e dotfiles estão acessíveis naturalmente
- **Neovim por stack** — o extra `astronvim` usa `NVIM_APPNAME` para dar a cada container sua própria config do AstroNvim com os language servers e plugins certos para aquela linguagem, sem conflito entre stacks
- **Shell idêntico ao host** — oh-my-zsh, antigen, powerlevel10k, fzf, todos os plugins que você já usa no host funcionam dentro do container sem configuração adicional

### Exemplos de uso

**Você vai trabalhar em um projeto Laravel:**
```bash
dmde create laravel          # Arch + PHP + Composer + nvm, pronto em minutos
dmde install dev-laravel astronvim   # AstroNvim com LSPs de PHP, Blade e TypeScript
dmde enter dev-laravel       # ambiente completo, editor configurado, shell familiar
```

**Você vai trabalhar em um projeto Python:**
```bash
dmde create python           # Arch + pyenv + poetry
dmde install dev-python astronvim   # AstroNvim com LSP de Python
dmde enter dev-python
```

**Você muda de máquina:**
```bash
git clone <este-repo>
dmde create laravel && dmde install dev-laravel astronvim
# ambiente idêntico ao anterior em poucos minutos
```

**Você quer começar do zero num stack específico:**
```bash
dmde rm dev-laravel          # remove container e limpa todo o tracking
dmde create laravel          # recria limpo
```

## Requirements

- [Distrobox](https://distrobox.it/)
- [Podman](https://podman.io/) or Docker

## CLI — `dmde`

The `dmde` command is the unified entry point for all operations. It is symlinked to `~/.local/bin/dmde` inside each container on setup.

```
dmde <command> [args...]
```

### Container commands

| Command | Description |
|---------|-------------|
| `dmde create <stack> [name]` | Create a new dev container |
| `dmde enter <container>` | Enter a container |
| `dmde rm <container>` | Remove a container |
| `dmde list` | List all containers |

### Extras commands

| Command | Description |
|---------|-------------|
| `dmde install <container> <extra> [extra2 ...]` | Install one or more extras into a container |
| `dmde extras` | List available extras and their dependencies |

### Examples

```bash
dmde create laravel              # creates dev-laravel
dmde create laravel my-api       # creates my-api with the laravel stack
dmde enter dev-laravel
dmde list
dmde install dev-laravel brew
dmde install dev-laravel astronvim   # installs git + neovim automatically
dmde extras
```

---

## Stacks

A stack is a pre-configured Arch Linux container with a language toolchain and shell environment.

| Stack | Container name | Tools |
|-------|---------------|-------|
| `laravel` | `dev-laravel` | PHP, Composer, nvm |
| `python` | `dev-python` | pyenv, poetry, pip |

All stacks share a common base (zsh, git, curl, fzf, btop, oh-my-zsh, antigen).

### Creating a container

```bash
dmde create laravel           # → dev-laravel
dmde create laravel my-api    # → my-api (custom name, laravel stack)
dmde create python
```

### Entering a container

```bash
dmde enter dev-laravel
```

---

## Extras

Extras are optional tools installed into a container after creation. Dependencies are resolved automatically.

| Extra | Depends on | Description |
|-------|-----------|-------------|
| `git` | — | Git via pacman |
| `neovim` | — | Neovim via pacman |
| `brew` | `git` | Homebrew for Linux |
| `lazyvim` | `git`, `neovim` | LazyVim starter config |
| `astronvim` | `git`, `neovim` | AstroNvim v4 with per-stack isolation |

### Installing extras

```bash
dmde install dev-laravel brew
dmde install dev-laravel astronvim       # installs git + neovim first automatically
dmde install dev-laravel brew astronvim  # multiple extras at once
```

### Shell drop-ins

Extras that modify the shell (PATH, aliases, env vars) write to `~/.zshrc.d/<name>.zsh`. These files are sourced automatically at startup. To disable an extra's shell config, delete its drop-in file.

### AstroNvim — per-stack isolation

The `astronvim` extra uses `NVIM_APPNAME` to give each stack its own isolated Neovim config, even when containers share `$HOME`.

```
~/.config/nvim-laravel/   →  dotfiles/astronvim/base/ + stacks/laravel/
~/.config/nvim-python/    →  dotfiles/astronvim/base/ + stacks/python/
```

The `~/.zshrc.d/astronvim.zsh` drop-in sets `NVIM_APPNAME` automatically based on the container's stack.

---

## Project structure

```
distrobox-my-dev-environment/
├── dmde                        # Main CLI (create, enter, rm, list, install, extras)
├── create.sh                   # Container creation logic
├── install.sh                  # Extras installer with dependency resolution
│
├── distrobox/
│   ├── lib/
│   │   └── base.sh             # Shared base setup (zsh, oh-my-zsh, dotfiles, dmde symlink)
│   ├── laravel/
│   │   └── setup.sh            # Laravel stack (PHP, Composer, nvm)
│   └── python/
│       └── setup.sh            # Python stack (pyenv, poetry)
│
├── extras/
│   ├── git/install.sh
│   ├── neovim/install.sh
│   ├── brew/install.sh
│   ├── astronvim/install.sh    # NVIM_APPNAME-based isolation
│   └── lazyvim/install.sh
│
├── dotfiles/
│   ├── base.zshrc              # Shared zsh config (sources ~/.zshrc.d/*)
│   ├── laravel/.zshrc
│   ├── python/.zshrc
│   └── astronvim/
│       ├── base/               # Shared AstroNvim Lua config
│       └── stacks/
│           ├── laravel/        # PHP, HTML-CSS, TypeScript, Blade packs
│           └── python/         # Python pack
│
└── tests/
    ├── helpers/mock.bash       # bats-core mock helpers
    ├── base.bats
    ├── create.bats
    ├── install.bats
    ├── dmde.bats
    ├── astronvim.bats
    ├── laravel.bats
    └── python.bats
```

---

## How extras work internally

`install.sh` reads a `DEPENDS=()` array from each extra's `install.sh` and installs dependencies first (recursive). Installed extras are tracked in `~/.local/share/dev-env/extras/<container>/` to avoid reinstalling.

The container's stack is stored in `~/.local/share/dev-env/containers/<container>/stack` at creation time and passed as the `STACK` environment variable to extra scripts.

---

## Adding a new stack

1. Create `distrobox/<stack>/setup.sh` — export `STACK`, source `base.sh`, install tools
2. Create `dotfiles/<stack>/.zshrc` — source `~/.zshrc_base`, add stack-specific env vars
3. Run `dmde create <stack>`

## Adding a new extra

1. Create `extras/<name>/install.sh` — declare `DEPENDS=()`, implement installation
2. Run `dmde install <container> <name>`
