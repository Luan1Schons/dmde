# distrobox-my-dev-environment

<p align="center">
  <img src="assets/img/logo-repo.png" alt="distrobox-my-dev-environment" width="300"/>
</p>

<p align="center">
  <a href="https://github.com/Luan1Schons/distrobox-my-dev-environment/actions/workflows/tests.yml">
    <img src="https://github.com/Luan1Schons/distrobox-my-dev-environment/actions/workflows/tests.yml/badge.svg" alt="Tests"/>
  </a>
  <a href="https://github.com/Luan1Schons/distrobox-my-dev-environment/blob/main/LICENSE">
    <img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License"/>
  </a>
  <img src="https://img.shields.io/badge/shell-bash%20%2F%20zsh-89E051?logo=gnubash&logoColor=white" alt="Shell"/>
  <img src="https://img.shields.io/badge/platform-Linux-FCC624?logo=linux&logoColor=black" alt="Platform"/>
  <img src="https://img.shields.io/badge/powered%20by-Distrobox-blue?logo=docker&logoColor=white" alt="Distrobox"/>
  <a href="https://github.com/Luan1Schons/distrobox-my-dev-environment/stargazers">
    <img src="https://img.shields.io/github/stars/Luan1Schons/distrobox-my-dev-environment" alt="Stars"/>
  </a>
</p>

<p align="center"><em>Um comando, um ambiente de desenvolvimento completo, idêntico em qualquer máquina Linux.</em></p>

---

## O problema

Programo em Laravel, Python e Node em vários projetos ao mesmo tempo. Cada troca de máquina ou reinstalação do sistema custava uma tarde reconfigurando editor, plugins, LSPs, versões de linguagem, fonte do terminal, plugins do zsh. E mesmo com essa tarde, os ambientes acabavam ligeiramente diferentes — algo que funcionava num lugar quebrava em outro.

## A solução

Este repo resolve isso de vez. Cada stack vive num container Linux isolado, criado por **um comando**, já com tudo pronto: bash configurado, AstroNvim com os LSPs certos da linguagem, Composer/nvm/pyenv/poetry conforme a stack, fzf, btop. Quiser zsh + oh-my-zsh + plugins? É um `dmde install <container> zsh` que liga toda a experiência por cima — opt-in.

O container compartilha o `$HOME` com o host (via [distrobox](https://distrobox.it/)), então arquivos, histórico do shell e Git ficam no lugar de sempre. Nenhuma cópia, nenhum bind mount manual.

> **Isto não é Docker.** Docker roda *serviços* — banco, API, fila. Isto aqui é o ambiente onde eu *programo*. Propósitos diferentes, ferramentas diferentes.

---

## Requisitos

- [Distrobox](https://distrobox.it/)
- [Podman](https://podman.io/) (recomendado) ou Docker

## Quickstart

```bash
# 1. Clone o repo
git clone https://github.com/Luan1Schons/distrobox-my-dev-environment.git
cd distrobox-my-dev-environment

# 2. Crie seu primeiro container (o setup linka `dmde` em ~/.local/bin)
./dmde create laravel

# 3. Entre
dmde enter dev-laravel
```

A partir do segundo `create`, `dmde` já está disponível globalmente (assumindo `~/.local/bin` no `$PATH`).

---

## Stacks

Uma **stack** é um container pré-configurado com o toolchain de uma linguagem.

| Stack     | Base         | Ferramentas principais             |
|-----------|--------------|------------------------------------|
| `laravel` | Arch Linux   | PHP, Composer, nvm                 |
| `python`  | Arch Linux   | pyenv, poetry, pip                 |
| `php85`   | Arch Linux   | PHP 8.5 nativo, Composer           |
| `php83`   | Arch Linux   | PHP 8.3 nativo, Composer           |
| `php84`   | Ubuntu 22.04 | PHP 8.4 (ondrej/php), Composer     |
| `php74`   | Ubuntu 22.04 | PHP 7.4 (ondrej/php), Composer     |
| `php73`   | Ubuntu 22.04 | PHP 7.3 (ondrej/php), Composer     |

Toda stack inclui uma base comum: bash configurado, git, curl, fzf, btop. Para a experiência com zsh + oh-my-zsh + plugins + powerlevel10k, instale o extra `zsh`.

O container default tem o nome `dev-<stack>`. Pra criar com nome customizado:
```bash
dmde create laravel meu-projeto    # → container "meu-projeto" com a stack laravel
```

### Versões customizadas

Algumas stacks aceitam uma variável de ambiente pra travar uma versão específica — útil pra manter várias versões em paralelo.

**Python** (padrão: 3.12.10):
```bash
PYTHON_VERSION=3.9.21 dmde create python              # Python 3.9 em dev-python
PYTHON_VERSION=3.9.21 dmde create python dev-py39     # Python 3.9 num container separado
```

Pra listar versões disponíveis, dentro do container:
```bash
pyenv install --list
```

### Extensões PHP

Cada stack PHP tem um arquivo `distrobox/<stack>/extensions` — uma extensão por linha. O setup lê e instala tudo automaticamente. Pra mudar, edite o arquivo e rode `dmde rebuild dev-<stack>`.

```text
# distrobox/php83/extensions
php83-gd
php83-intl
php83-sodium
php83-pgsql
php83-sqlite
php83-redis        # adicione aqui
```

> **Convenção de naming:**
> - Stacks Arch (`php83`, `php85`) → prefixo `phpXY-` (ex: `php83-redis`)
> - Stacks Ubuntu (`php73`, `php74`, `php84`) → prefixo `phpX.Y-` (ex: `php8.4-redis`)

---

## Extras

Extras são ferramentas opcionais instaladas **após** a criação do container. Dependências são resolvidas automaticamente.

| Extra       | Depende de        | Descrição                                       |
|-------------|-------------------|-------------------------------------------------|
| `git`       | —                 | Git                                             |
| `neovim`    | —                 | Neovim                                          |
| `zsh`       | —                 | zsh + oh-my-zsh + antigen + powerlevel10k       |
| `brew`      | `git`             | Homebrew para Linux                             |
| `lazyvim`   | `git`, `neovim`   | Config inicial do LazyVim                       |
| `astronvim` | `git`, `neovim`   | AstroNvim v4 com isolamento de config por stack |

```bash
dmde install dev-laravel zsh                     # opt in para a experiência completa do zsh
dmde install dev-laravel brew                    # instala um
dmde install dev-laravel astronvim               # puxa git + neovim automaticamente
dmde install dev-laravel brew astronvim          # múltiplos de uma vez
dmde uninstall dev-laravel brew                  # desinstala (bloqueado se outro extra depender dele)
```

### Drop-ins de shell

Extras que mexem com o shell (`PATH`, aliases, env vars) escrevem em **dois** lugares: `~/.bashrc.d/<nome>.sh` (sempre carregado) e `~/.zshrc.d/<nome>.zsh` (carregado se você instalou o extra `zsh`). O conteúdo é POSIX e idêntico entre os dois arquivos. Pra desativar a config de shell de um extra sem desinstalar, basta apagar o drop-in da shell que você usa.

### AstroNvim — uma config isolada por stack

O extra `astronvim` usa `NVIM_APPNAME` pra dar a cada stack sua própria config do Neovim, mesmo com `$HOME` compartilhado:

```
~/.config/nvim-laravel/   →  dotfiles/astronvim/base/ + stacks/laravel/
~/.config/nvim-python/    →  dotfiles/astronvim/base/ + stacks/python/
~/.config/nvim-php85/     →  dotfiles/astronvim/base/ + stacks/php85/
```

O drop-in `~/.zshrc.d/astronvim.zsh` resolve a stack do container atual e exporta `NVIM_APPNAME` corretamente.

---

## CLI — `dmde`

`dmde` é o ponto de entrada único. Após o primeiro `create`, fica linkado em `~/.local/bin/dmde`.

| Comando                                  | O que faz                                                          |
|------------------------------------------|--------------------------------------------------------------------|
| `dmde create <stack> [nome]`             | Cria um container; nome opcional (default: `dev-<stack>`)          |
| `dmde enter <container>`                 | Entra no container                                                 |
| `dmde rm <container>`                    | Remove o container e limpa o tracking                              |
| `dmde rebuild <container>`               | Recria do zero usando a stack original (`rm -f` + `create`)        |
| `dmde list`                              | Lista todos os containers do distrobox                             |
| `dmde status`                            | Mostra os containers gerenciados, suas stacks e extras instalados  |
| `dmde stacks`                            | Lista as stacks disponíveis                                        |
| `dmde logs <container>`                  | Mostra a saída capturada de `create`/`install`/`rm`                |
| `dmde install <container> <extra>...`    | Instala um ou mais extras (resolve dependências automaticamente)   |
| `dmde uninstall <container> <extra>`     | Desinstala um extra                                                |
| `dmde extras`                            | Lista os extras disponíveis com suas dependências                  |
| `dmde help`                              | Mostra ajuda                                                       |

### Exemplos

```bash
dmde stacks                              # ver o catálogo
dmde create laravel                      # cria dev-laravel
dmde create laravel meu-api              # cria com nome customizado
dmde install dev-laravel astronvim       # AstroNvim + git + neovim
dmde status                              # quem tem o quê
dmde enter dev-laravel                   # bora trabalhar

# algo deu errado durante o setup?
dmde logs dev-laravel                    # veja a saída completa

# reset rápido sem digitar a stack de novo
dmde rebuild dev-laravel
```

### Onde ficam os logs

`dmde` registra a saída de `create`, `install`, `rm`, `rebuild` e `uninstall` em `~/.local/share/dev-env/logs/<container>.log` (append, com timestamp e exit code). É só rodar `dmde logs <container>` pra ver, ou abrir o arquivo direto.

---

## Como funciona internamente

**Tracking de containers.** No momento do `create`, o nome da stack é salvo em `~/.local/share/dev-env/containers/<container>/stack`. É esse arquivo que permite `dmde status`, `dmde rebuild` e o `dmde uninstall` saberem com o que estão lidando.

**Tracking de extras.** Cada extra instalado deixa um marcador vazio em `~/.local/share/dev-env/extras/<container>/<extra>`. O `install.sh` lê o array `DEPENDS=()` do `install.sh` de cada extra e instala as dependências primeiro (recursivamente), pulando o que já tem marcador.

**Limpeza no `rm`.** Ao remover um container, o tracking de extras e os drop-ins de shell são apagados — exceto drop-ins ainda em uso por outro container, que ficam intactos.

**Detecção de container.** Comandos que precisam de `distrobox` (todos exceto `stacks`, `extras`, `logs`, `help`) verificam `/run/.containerenv` e abortam com mensagem clara se forem chamados de dentro de um container.

<details>
<summary><strong>Estrutura do projeto</strong></summary>

```
distrobox-my-dev-environment/
├── dmde                              # CLI principal
├── create.sh                         # Lógica de criação de containers
├── install.sh                        # Instalador de extras com resolução de dependências
│
├── distrobox/
│   ├── lib/
│   │   ├── base.sh                   # Setup base Arch
│   │   ├── base-ubuntu.sh            # Setup base Ubuntu
│   │   └── php-setup.sh              # Helpers compartilhados das stacks PHP
│   ├── laravel/setup.sh              # Stack Laravel (PHP, Composer, nvm)
│   ├── python/setup.sh               # Stack Python (pyenv, poetry)
│   ├── php85/                        # PHP 8.5 (Arch nativo)
│   │   ├── setup.sh
│   │   ├── extensions                # uma extensão por linha
│   │   └── meta                      # DESCRIPTION / BASE para `dmde stacks`
│   ├── php83/                        # PHP 8.3 (Arch nativo)
│   ├── php84/                        # PHP 8.4 (Ubuntu + ondrej/php)
│   ├── php74/                        # PHP 7.4 (Ubuntu + ondrej/php)
│   └── php73/                        # PHP 7.3 (Ubuntu + ondrej/php)
│
├── extras/
│   ├── core/
│   │   ├── git/install.sh
│   │   ├── neovim/install.sh
│   │   ├── brew/install.sh
│   │   └── zsh/                      # zsh + oh-my-zsh + antigen + p10k (opt-in)
│   │       ├── install.sh
│   │       └── uninstall.sh
│   └── editors/
│       ├── astronvim/install.sh      # Isolamento via NVIM_APPNAME
│       └── lazyvim/install.sh
│
├── dotfiles/
│   ├── base.bashrc                   # Base bash (carrega ~/.bashrc.d/*) — default
│   ├── base.zshrc                    # Base zsh (oh-my-zsh + plugins) — usada pelo extra zsh
│   ├── laravel/
│   │   ├── env.sh                    # exports POSIX (carregado por bash e zsh)
│   │   ├── .bashrc
│   │   └── .zshrc
│   ├── python/                       # mesmo padrão: env.sh + .bashrc + .zshrc
│   ├── php85/, php83/, php84/, php74/, php73/
│   ├── zsh/_dmde                     # Completion zsh do dmde
│   └── astronvim/
│       ├── base/                     # Config Lua compartilhada
│       └── stacks/<stack>/           # Packs específicos por stack
│
└── tests/                            # bats-core + mocks (125 testes)
```

</details>

---

## Contribuindo

### Adicionando uma stack

1. **`distrobox/<stack>/setup.sh`** — exporte `STACK`, faça `source` do `base.sh` (Arch) ou `base-ubuntu.sh` (Ubuntu) e instale as ferramentas
2. **`distrobox/<stack>/meta`** *(opcional)* — `DESCRIPTION=` e `BASE=` para aparecer em `dmde stacks`
3. **`distrobox/<stack>/extensions`** *(opcional, stacks PHP)* — uma extensão por linha; o helper `_php_install_extensions_from_file` instala automaticamente
4. **`dotfiles/<stack>/env.sh`** *(opcional)* — exports POSIX comuns a bash e zsh (PATH, NVM_DIR, etc.)
5. **`dotfiles/<stack>/.bashrc`** — `source ~/.bashrc_base`, opcionalmente sourcer `env.sh`
6. **`dotfiles/<stack>/.zshrc`** *(opcional)* — equivalente para zsh, usado se o extra `zsh` estiver instalado
7. Rode `dmde create <stack>` pra testar

### Adicionando um extra

1. **`extras/<categoria>/<nome>/install.sh`** — declare `DEPENDS=(...)` e implemente a instalação
2. *(opcional)* `extras/<categoria>/<nome>/uninstall.sh` — pra cleanup explícito além do que `dmde rm` já faz
3. Rode `dmde install <container> <nome>` pra testar
