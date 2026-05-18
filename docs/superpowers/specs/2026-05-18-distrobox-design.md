# Distrobox Dev Environment — Design Spec

**Date:** 2026-05-18  
**Status:** Approved

## Objetivo

Repositório para criar ambientes de desenvolvimento isolados e reproduzíveis usando Distrobox com Arch Linux como base. Cada stack (Laravel, Python, Rust, etc.) tem seu próprio container com ferramentas específicas, mas todos compartilham a mesma base visual e de shell.

---

## Estrutura de Arquivos

```
distrobox-my-dev-environment/
├── create.sh                        # Ponto de entrada: ./create.sh <stack>
├── distrobox/
│   ├── lib/
│   │   └── base.sh                  # Base compartilhada por todos os containers
│   ├── laravel/
│   │   └── setup.sh                 # sources lib/base.sh + PHP, Composer, Node
│   └── python/
│       └── setup.sh                 # sources lib/base.sh + pyenv, pip, poetry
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
```

---

## Convenções

- Nome dos containers: `dev-<stack>` (ex: `dev-laravel`, `dev-python`)
- Distro base: `archlinux:latest` para todos os stacks
- Dotfiles: sempre via symlink (nunca copiados), aproveitando que o Distrobox monta o home do host
- Cada `setup.sh` usa `set -euo pipefail` para falhar rápido em erros
- Adicionar novo stack: criar `distrobox/<stack>/setup.sh` e `dotfiles/<stack>/.zshrc`

---

## Adicionando Novos Stacks

Para adicionar, por exemplo, Rust:
1. Criar `distrobox/rust/setup.sh` (source base.sh + instalar rustup)
2. Criar `dotfiles/rust/.zshrc` (source ~/.zshrc_base + PATH do cargo)
3. Rodar `./create.sh rust`
