# Distrobox Dev Environment — Design Spec

**Date:** 2026-05-18  
**Status:** Approved

## Objetivo

Repositório para criar ambientes de desenvolvimento isolados e reproduzíveis usando Distrobox com Arch Linux como base. Cada stack (Laravel, Python, Rust, etc.) tem seu próprio container com ferramentas específicas, mas todos compartilham a mesma base visual e de shell.

---

## Estrutura de Arquivos

```
distrobox-my-dev-environment/
├── create.sh                        # Cria container: ./create.sh <stack>
├── install.sh                       # Instala extras: ./install.sh <container> <extra>
├── distrobox/
│   ├── lib/
│   │   └── base.sh                  # Base compartilhada por todos os containers
│   ├── laravel/
│   │   └── setup.sh                 # sources lib/base.sh + PHP, Composer, Node
│   └── python/
│       └── setup.sh                 # sources lib/base.sh + pyenv, pip, poetry
├── extras/
│   ├── brew/
│   │   └── install.sh               # Instala Homebrew
│   ├── neovim/
│   │   └── install.sh               # pacman -S neovim + config base
│   ├── astronvim/
│   │   └── install.sh               # DEPENDS=(neovim); clona config AstroNvim
│   └── lazyvim/
│       └── install.sh               # DEPENDS=(neovim); clona config LazyVim
├── dotfiles/
│   ├── base.zshrc                   # Config zsh base (p10k, antigen, plugins comuns)
│   ├── laravel/
│   │   └── .zshrc                   # source ~/.zshrc_base + env/aliases do Laravel
│   └── python/
│       └── .zshrc                   # source ~/.zshrc_base + env/aliases do Python
├── docs/
│   └── superpowers/specs/
│       └── 2026-05-18-distrobox-design.md
└── scripts/                         # Scripts utilitários futuros
```

---

## Componentes

### `create.sh` (roda no host)

Ponto de entrada único. Recebe o nome do stack como argumento.

**Responsabilidades:**
1. Validar que o argumento foi passado
2. Validar que `distrobox/<stack>/setup.sh` existe
3. Criar container Arch: `distrobox create --name dev-<stack> --image archlinux:latest`
4. Executar setup dentro do container: `distrobox run --name dev-<stack> -- bash <path>/distrobox/<stack>/setup.sh`

**Uso:**
```bash
./create.sh laravel    # cria container dev-laravel
./create.sh python     # cria container dev-python
```

---

### `distrobox/lib/base.sh` (roda dentro do container)

Script compartilhado sourced por todos os `setup.sh`. Garante que a base seja idêntica em todos os containers.

**Responsabilidades:**
1. Atualizar sistema: `pacman -Syu --noconfirm`
2. Instalar pacotes base: `git curl wget zsh unzip fzf btop`
3. Definir zsh como shell padrão (`chsh -s $(which zsh)`)
4. Instalar oh-my-zsh (modo unattended)
5. Instalar antigen
6. Instalar powerlevel10k via antigen
7. Criar symlinks dos dotfiles usando a variável `$STACK` exportada pelo `setup.sh` chamador:
   - `~/.zshrc` → `<repo>/dotfiles/$STACK/.zshrc`
   - `~/.zshrc_base` → `<repo>/dotfiles/base.zshrc`

O path do repositório é derivado da localização do próprio script (`BASH_SOURCE[0]`).

---

### `distrobox/<stack>/setup.sh` (roda dentro do container)

Script autocontido por stack. Sources `lib/base.sh` e adiciona ferramentas específicas.

Cada `setup.sh` exporta `STACK` antes de source `base.sh`, para que base.sh saiba qual dotfile symlinkar.

**Exemplo — Laravel:**
```bash
#!/usr/bin/env bash
set -euo pipefail
export STACK="laravel"
source "$(dirname "$0")/../lib/base.sh"

# PHP, Composer
pacman -S --noconfirm php composer

# Node via nvm
curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
```

**Exemplo — Python:**
```bash
#!/usr/bin/env bash
set -euo pipefail
export STACK="python"
source "$(dirname "$0")/../lib/base.sh"

# pyenv dependencies + pyenv
pacman -S --noconfirm pyenv python-poetry
```

---

### Dotfiles

**`dotfiles/base.zshrc`** — configuração base extraída do `.zshrc` atual:
- PATH exports comuns
- oh-my-zsh + antigen + plugins (git, fzf, syntax-highlighting, autosuggestions, etc.)
- powerlevel10k
- Aliases docker
- fzf config

**`dotfiles/<stack>/.zshrc`** — específico do stack:
```bash
source ~/.zshrc_base
# env vars e aliases específicos do stack
```

Exemplo Laravel:
```bash
source ~/.zshrc_base
export PATH="$HOME/.composer/vendor/bin:$PATH"
```

Exemplo Python:
```bash
source ~/.zshrc_base
export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
```

---

## Extras

Extras são ferramentas opcionais instaláveis em containers já existentes. Inspirados no modelo PKGBUILD do Arch, cada extra declara suas dependências num array `DEPENDS`.

### Estrutura de um extra

```bash
#!/usr/bin/env bash
# extras/astronvim/install.sh
DEPENDS=(neovim)

# instalação...
git clone --depth 1 https://github.com/AstroNvim/template ~/.config/nvim
```

### `install.sh` (raiz, roda no host)

1. Valida que o container existe (`distrobox list`)
2. Lê o array `DEPENDS` do extra
3. Instala cada dependência recursivamente (verifica se já instalada antes de reinstalar)
4. Instala o extra dentro do container via `distrobox run`

**Uso:**
```bash
./install.sh dev-laravel brew          # instala Homebrew
./install.sh dev-laravel astronvim     # instala neovim primeiro, depois AstroNvim
./install.sh dev-laravel lazyvim       # instala neovim primeiro, depois LazyVim
```

### Extras disponíveis

| Extra | Dependências | O que faz |
|-------|-------------|-----------|
| `brew` | — | Instala Homebrew |
| `neovim` | — | `pacman -S neovim` + config mínima |
| `astronvim` | `neovim` | Clona template AstroNvim em `~/.config/nvim` |
| `lazyvim` | `neovim` | Clona starter LazyVim em `~/.config/nvim` |

---

## Shell Drop-in Configs (`~/.zshrc.d/`)

Extras that need to modify the shell environment (PATH, aliases, completions) write a `.zsh` drop-in file to `~/.zshrc.d/` instead of modifying shared files. `dotfiles/base.zshrc` sources all `*.zsh` files in that directory at startup.

**Lifecycle:**
- `base.sh` creates `~/.zshrc.d/` during container setup
- Each extra writes its own file: `~/.zshrc.d/<name>.zsh`
- To disable an extra's shell config: remove its drop-in file

**Convention for extras that need shell config:**
```bash
mkdir -p "${HOME}/.zshrc.d"
cat > "${HOME}/.zshrc.d/<name>.zsh" << 'EOF'
# shell config for <name>
export PATH="..."
EOF
```

**Examples:**
- `extras/brew/install.sh` → creates `~/.zshrc.d/brew.zsh`
- A future `extras/turso/install.sh` → creates `~/.zshrc.d/turso.zsh`
- A future `extras/rust/install.sh` → creates `~/.zshrc.d/cargo.zsh`

---

## Fluxo de Uso

```bash
# 1. Clonar o repositório no host
git clone <repo> ~/dev-env
cd ~/dev-env

# 2. Criar um container
./create.sh laravel

# 3. Entrar no container
distrobox enter dev-laravel
# → zsh com p10k + ambiente Laravel completo

# 4. (Opcional) Instalar extras depois
./install.sh dev-laravel astronvim
# → resolve neovim como dep, instala AstroNvim
```

---

## Convenções

- Nome dos containers: `dev-<stack>` (ex: `dev-laravel`, `dev-python`)
- Distro base: `archlinux:latest` para todos os stacks
- Dotfiles: sempre via symlink (nunca copiados), aproveitando que o Distrobox monta o home do host
- Cada script usa `set -euo pipefail` para falhar rápido em erros
- Adicionar novo stack: criar `distrobox/<stack>/setup.sh` e `dotfiles/<stack>/.zshrc`
- Adicionar novo extra: criar `extras/<nome>/install.sh` com `DEPENDS=()` declarado no topo

---

## Adicionando Novos Stacks

Para adicionar, por exemplo, Rust:
1. Criar `distrobox/rust/setup.sh` (source base.sh + instalar rustup)
2. Criar `dotfiles/rust/.zshrc` (source ~/.zshrc_base + PATH do cargo)
3. Rodar `./create.sh rust`

## Adicionando Novos Extras

Para adicionar, por exemplo, `tmux`:
1. Criar `extras/tmux/install.sh` com `DEPENDS=()` e `pacman -S tmux`
2. Rodar `./install.sh dev-laravel tmux`
