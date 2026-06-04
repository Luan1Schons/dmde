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

## O que é isso?

Este projeto é um **gerenciador de ambientes de desenvolvimento conteinerizados**. Ele automatiza a criação de ambientes de programação isolados usando [Distrobox](https://distrobox.it/) (com Podman ou Docker), eliminando a fricção de configurar ferramentas, editores, LSPs e versões de linguagem do zero a cada máquina nova.

### Por que isso existe?

Configurar um ambiente de desenvolvimento é repetitivo e frágil:

- **Tempo perdido:** cada máquina nova ou SO reinstalado exige horas reinstalando e afinando o toolchain (linguagens, editores, LSPs, plugins de shell, fontes).
- **Inconsistência:** mesmo seguindo os mesmos passos, ambientes manuais acabam sutilmente diferentes — o famoso "na minha máquina funciona".
- **Conflitos:** ter múltiplas versões de PHP, Python ou Node convivendo no mesmo sistema é uma fonte constante de atrito.

### Como este projeto resolve

Cada stack de linguagem (Laravel, Python, PHP 8.3, PHP 7.4, etc.) vive em um **container Linux isolado**, criado com um único comando. O container já nasce com tudo configurado: shell, editor com LSPs corretos, gerenciadores de dependência, ferramentas CLI. O container compartilha o `$HOME` do host via Distrobox — sem montagens manuais, sem copiar arquivos, sem sair do seu diretório de trabalho habitual.

> **Importante:** isso não é Docker para rodar serviços (banco, API, fila). Isso é o ambiente onde você **programa** — seu terminal, seu editor, suas ferramentas de linha de comando.

---

## Como funciona o modelo mental

```
┌──────────────────────────────────────────────────┐
│  Seu Linux (host)                                │
│                                                  │
│  ~/projetos/          ← seus arquivos reais      │
│  ~/.gitconfig         ← sua identidade           │
│  ~/.ssh/              ← suas chaves              │
│                                                  │
│  ┌─ dev-laravel ─────────────────────────────┐   │
│  │ Arch Linux                                │   │
│  │ php, composer, nvm, fzf, btop             │   │
│  │ bash configurado, nvim com LSPs PHP       │   │
│  │                                            │   │
│  │  Compartilha $HOME com o host              │   │
│  │  → edita ~/projetos/api diretamente       │   │
│  └───────────────────────────────────────────┘   │
│                                                  │
│  ┌─ dev-python ─────────────────────────────┐    │
│  │ Arch Linux                                │   │
│  │ pyenv, poetry, pip, fzf, btop             │   │
│  │ bash configurado, nvim com LSPs Python    │   │
│  │                                            │   │
│  │  Compartilha $HOME com o host              │   │
│  │  → edita ~/projetos/ml-service diretamente │   │
│  └───────────────────────────────────────────┘   │
│                                                  │
│  ┌─ dev-php74 ──────────────────────────────┐    │
│  │ Ubuntu 22.04 + PHP 7.4 (ondrej/ppa)      │   │
│  │ Composer, bash configurado                │   │
│  │ → para dar manutenção em sistema legado   │   │
│  └───────────────────────────────────────────┘   │
└──────────────────────────────────────────────────┘
```

Cada container é isolado (sem conflitos de dependência entre si), mas todos enxergam os mesmos arquivos — porque compartilham o mesmo `$HOME`.

### O conceito de Stack

Uma **stack** define o toolchain de uma linguagem ou framework. Cada stack especifica:
- Qual imagem base usar (Arch Linux ou Ubuntu)
- Quais pacotes instalar (php, composer, nvm, pyenv, poetry...)
- Quais dotfiles de shell injetar (.bashrc, .zshrc, variáveis de ambiente)
- Quais extensões habilitar (no caso de PHP)

### O conceito de Extra

**Extras** são ferramentas opcionais instaladas após o container já existir. Exemplos: zsh (com oh-my-zsh e plugins), Neovim com AstroNvim, Homebrew. Extras têm dependências declaradas e resolvidas automaticamente — instalar `astronvim` puxa `git` e `neovim` como dependências.

---

## Requisitos

| Ferramenta | Por quê |
|---|---|
| [Distrobox](https://distrobox.it/) | Cria e gerencia os containers que compartilham o `$HOME` |
| [Podman](https://podman.io/) (recomendado) ou Docker | Runtime de containers por trás do Distrobox |

Instale com o gerenciador de pacotes da sua distribuição:
```bash
# Arch
sudo pacman -S distrobox podman

# Ubuntu/Debian
sudo apt install distrobox podman

# Fedora
sudo dnf install distrobox podman
```

---

## Primeiros passos

```bash
# 1. Clone o repositório
git clone https://github.com/Luan1Schons/distrobox-my-dev-environment.git
cd distrobox-my-dev-environment

# 2. Crie seu primeiro container (o setup linka o CLI `dmde` em ~/.local/bin)
./dmde create laravel

# 3. Entre no ambiente
dmde enter dev-laravel
```

A partir do segundo `create`, `dmde` já está disponível globalmente (assumindo `~/.local/bin` no `$PATH`).

### Fluxo de trabalho típico

```bash
# Dia 1: configurar o ambiente do zero
dmde create laravel meu-projeto    # container "meu-projeto" com stack Laravel
dmde install meu-projeto zsh       # zsh + oh-my-zsh + plugins + powerlevel10k
dmde install meu-projeto astronvim # Neovim + AstroNvim com LSPs PHP
dmde enter meu-projeto             # pronto para programar

# Dia a dia: entrar e trabalhar
dmde enter meu-projeto
# ... codar, rodar testes, git commit, tudo normalmente

# Verificar o estado das coisas
dmde status                        # containers, stacks, extras instalados

# Algo deu errado no setup?
dmde logs meu-projeto              # saída completa com timestamps

# Resetar do zero sem redigitar a stack
dmde rebuild meu-projeto
```

---

## Stacks disponíveis

| Stack     | Imagem base   | Inclui                                | Use caso                                  |
|-----------|---------------|---------------------------------------|-------------------------------------------|
| `laravel` | Arch Linux    | PHP, Composer, nvm                    | Desenvolvimento Laravel/PHP com Node.js   |
| `python`  | Arch Linux    | pyenv, poetry, pip                    | Projetos Python com versão configurável   |
| `php85`   | Arch Linux    | PHP 8.5 nativo, Composer              | PHP 8.5 isolado (apenas linguagem)        |
| `php83`   | Arch Linux    | PHP 8.3 nativo, Composer              | PHP 8.3 isolado (apenas linguagem)        |
| `php84`   | Ubuntu 22.04  | PHP 8.4 (ppa:ondrej/php), Composer    | PHP 8.4 isolado em base LTS               |
| `php74`   | Ubuntu 22.04  | PHP 7.4 (ppa:ondrej/php), Composer    | Manutenção de sistemas legados            |
| `php73`   | Ubuntu 22.04  | PHP 7.3 (ppa:ondrej/php), Composer    | Manutenção de sistemas legados            |

> Stacks baseadas em Ubuntu usam o [ppa:ondrej/php](https://launchpad.net/~ondrej/+archive/ubuntu/php) para versões de PHP não disponíveis nos repositórios oficiais do Ubuntu 22.04.

Toda stack inclui uma base comum independente da linguagem: bash configurado (com prompt git-aware), git, curl, fzf, btop.

### Nomeando containers

O nome padrão do container é `dev-<stack>`. Para usar um nome customizado:

```bash
dmde create laravel app-api      # container "app-api" com stack laravel
dmde create python ml-service    # container "ml-service" com stack python
```

Os comandos aceitam tanto o nome curto quanto o prefixado — `dmde enter app-api` e `dmde enter dev-app-api` funcionam igual quando o prefixo `dev-` está presente.

### Python: versão customizada

A stack Python permite travar uma versão específica via variável de ambiente (padrão: 3.12.10):

```bash
PYTHON_VERSION=3.9.21 dmde create python dev-py39   # Python 3.9
PYTHON_VERSION=3.11.9 dmde create python dev-py311  # Python 3.11
```

Para listar todas as versões disponíveis, entre no container e execute:
```bash
pyenv install --list
```

### PHP: extensões customizáveis

Cada stack PHP tem um arquivo `distrobox/<stack>/extensions` — uma extensão por linha. O setup lê e instala tudo automaticamente. Para mudar, edite o arquivo e rode `dmde rebuild dev-<stack>`.

```text
# distrobox/php83/extensions
php83-gd
php83-intl
php83-sodium
php83-pgsql
php83-sqlite
php83-redis        # adicione aqui
```

Convenção de nomenclatura:
- Stacks Arch (`php83`, `php85`) → prefixo `phpXY-` (ex: `php83-redis`)
- Stacks Ubuntu (`php73`, `php74`, `php84`) → prefixo `phpX.Y-` (ex: `php8.4-redis`)

---

## Extras: ferramentas opcionais

Extras são instalados após a criação do container. Cada extra declara suas dependências, que são resolvidas recursivamente antes da instalação.

| Extra       | Depende de        | O que instala                                     |
|-------------|-------------------|---------------------------------------------------|
| `git`       | —                 | Git via gerenciador de pacotes                    |
| `neovim`    | —                 | Neovim                                            |
| `zsh`       | —                 | zsh + oh-my-zsh + antigen + powerlevel10k         |
| `brew`      | `git`             | Homebrew para Linux                               |
| `lazyvim`   | `git`, `neovim`   | Config inicial do LazyVim                         |
| `astronvim` | `git`, `neovim`   | AstroNvim v4 com isolamento de config por stack   |

### Uso

```bash
dmde install dev-laravel zsh          # experiência completa do zsh
dmde install dev-laravel astronvim    # puxa git + neovim automaticamente
dmde install dev-laravel brew         # Homebrew (depende de git)
dmde install dev-laravel zsh astronvim brew  # múltiplos de uma vez

dmde uninstall dev-laravel brew       # desinstala (bloqueado se outro extra depender)
```

### Drop-ins de shell

Extras que mexem com o shell (`PATH`, aliases, env vars) escrevem arquivos de configuração em **dois** lugares:

```
~/.bashrc.d/<nome>.sh    # carregado sempre (bash)
~/.zshrc.d/<nome>.zsh    # carregado se o extra zsh estiver instalado
```

O conteúdo é POSIX e idêntico entre os dois arquivos. Para desativar a config de shell de um extra sem desinstalá-lo, basta apagar o drop-in correspondente.

### AstroNvim: uma config isolada por stack

O extra `astronvim` usa a variável `NVIM_APPNAME` para dar a cada stack sua própria configuração do Neovim — sem conflitos, mesmo com `$HOME` compartilhado:

```
~/.config/nvim-laravel/   →  config base + LSPs PHP, HTML-CSS, TypeScript
~/.config/nvim-python/    →  config base + LSP Python
~/.config/nvim-php85/     →  config base + LSP PHP
```

O drop-in `~/.bashrc.d/astronvim.sh` exporta automaticamente `NVIM_APPNAME=nvim-<stack>` ao entrar no container. Basta abrir o `nvim` normalmente.

---

## CLI de referência: `dmde`

`dmde` é o ponto de entrada único para tudo. Após o primeiro `create`, fica linkado em `~/.local/bin/dmde`.

| Comando                                  | O que faz                                                           |
|------------------------------------------|---------------------------------------------------------------------|
| `dmde create <stack> [nome]`             | Cria um container; nome opcional (default: `dev-<stack>`)           |
| `dmde enter <container>`                 | Entra no container com `bash -l`                                    |
| `dmde rm <container>`                    | Remove o container e limpa tracking + drop-ins                      |
| `dmde rebuild <container>`               | Recria do zero usando a stack original (`rm -f` + `create`)         |
| `dmde list`                              | Lista todos os containers do Distrobox                              |
| `dmde status`                            | Mostra containers gerenciados, stacks e extras instalados           |
| `dmde stacks`                            | Lista stacks disponíveis com descrição e imagem base                |
| `dmde logs <container>`                  | Mostra logs timestampados de create/install/rm/rebuild/uninstall   |
| `dmde install <container> <extra>...`    | Instala extras (resolve dependências recursivamente)                |
| `dmde uninstall <container> <extra>`     | Desinstala um extra (bloqueado se houver dependentes)               |
| `dmde extras`                            | Lista extras disponíveis com suas dependências                      |
| `dmde help`                              | Tela de ajuda completa                                              |

### Onde os logs ficam

Toda operação de create, install, rm, rebuild e uninstall registra a saída em `~/.local/share/dev-env/logs/<container>.log` (append, com timestamp e exit code). Use `dmde logs <container>` para visualizar ou abra o arquivo diretamente.

---

## Funcionamento interno

### Tracking de containers

No momento do `create`, o nome da stack é salvo em:
```
~/.local/share/dev-env/containers/<container>/stack
```
Esse arquivo permite que `dmde status`, `dmde rebuild` e `dmde uninstall` saibam qual stack originou cada container.

### Tracking de extras

Cada extra instalado deixa um arquivo marcador vazio em:
```
~/.local/share/dev-env/extras/<container>/<extra>
```
O instalador lê o array `DEPENDS=()` do `install.sh` de cada extra e resolve as dependências recursivamente, pulando o que já tem marcador. Dependências circulares são evitadas pela verificação do marcador antes da instalação.

### Limpeza no `dmde rm`

Ao remover um container:
1. O container Distrobox é apagado
2. Os marcadores de tracking do container são removidos
3. Os drop-ins de shell (`~/.bashrc.d/*.sh`, `~/.zshrc.d/*.zsh`) são apagados — **exceto** se outro container ainda estiver usando o mesmo extra

### Detecção de container

Comandos que precisam de `distrobox` verificam `/run/.containerenv` e abortam com mensagem clara se executados de dentro de um container.

---

## Customizando para seu uso

O projeto é feito para ser adaptado. A arquitetura de stacks e extras foi desenhada para extensão simples.

### Adicionando uma stack de linguagem

Suponha que você queira uma stack para Go:

1. Crie `distrobox/go/setup.sh`:
```bash
#!/usr/bin/env bash
set -euo pipefail
export STACK="go"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/base.sh"

sudo pacman -S --noconfirm --needed go
```

2. Crie `distrobox/go/meta`:
```text
DESCRIPTION="Go toolchain"
BASE="Arch Linux"
```

3. Crie `dotfiles/go/.bashrc`:
```bash
source ~/.bashrc_base
export PATH="$HOME/go/bin:$PATH"
```

4. Crie `dotfiles/go/.zshrc` (para usuários do extra zsh):
```bash
source ~/.zshrc_base
source "$(dirname "${BASH_SOURCE[0]}")/env.sh"
```

5. Teste: `./dmde create go`

### Adicionando um extra

1. Crie `extras/<categoria>/<nome>/install.sh`:
```bash
#!/usr/bin/env bash
set -euo pipefail
DEPENDS=(git)

# sua lógica de instalação aqui
```

2. Opcionalmente crie `uninstall.sh` para limpeza adicional.

3. Teste: `dmde install dev-laravel <nome>`

---

## Estrutura do projeto

<details>
<summary>Clique para expandir a árvore completa</summary>

```
distrobox-my-dev-environment/
├── dmde                              # CLI principal (bash puro, 453 linhas)
├── create.sh                         # Lógica de criação de containers
├── install.sh                        # Instalador de extras com resolução de dependências
│
├── distrobox/
│   ├── lib/
│   │   ├── base.sh                   # Setup base Arch (bash, git, fzf, btop)
│   │   ├── base-ubuntu.sh            # Setup base Ubuntu
│   │   └── php-setup.sh              # Helpers compartilhados (extensões, Composer)
│   ├── laravel/setup.sh              # Stack Laravel
│   ├── python/setup.sh               # Stack Python
│   ├── php85/                        # PHP 8.5 (Arch)
│   │   ├── setup.sh
│   │   ├── extensions                # uma extensão por linha
│   │   └── meta                      # DESCRIPTION / BASE
│   ├── php83/, php84/, php74/, php73/
│
├── extras/
│   ├── core/
│   │   ├── git/install.sh
│   │   ├── neovim/install.sh
│   │   ├── brew/install.sh
│   │   └── zsh/
│   │       ├── install.sh            # zsh + oh-my-zsh + antigen + p10k
│   │       └── uninstall.sh
│   └── editors/
│       ├── astronvim/install.sh      # Isolamento via NVIM_APPNAME
│       └── lazyvim/install.sh
│
├── dotfiles/
│   ├── base.bashrc                   # Base bash (prompt git, fzf, ~/.bashrc.d/*)
│   ├── base.zshrc                    # Base zsh (oh-my-zsh + plugins + p10k)
│   ├── laravel/
│   │   ├── env.sh                    # exports POSIX (bash e zsh)
│   │   ├── .bashrc                   # source ~/.bashrc_base + env.sh
│   │   └── .zshrc                    # source ~/.zshrc_base + env.sh
│   ├── python/                       # mesmo padrão
│   ├── php85/, php83/, php84/, php74/, php73/
│   ├── zsh/_dmde                     # Zsh completion do dmde
│   └── astronvim/
│       ├── base/                     # Config Lua compartilhada (AstroNvim v4)
│       │   ├── init.lua
│       │   └── lua/
│       │       ├── lazy_setup.lua
│       │       └── plugins/
│       └── stacks/<stack>/           # Packs de linguagem por stack
│           └── community.lua
│
├── assets/                           # Logo e imagens
├── tests/                            # 125+ testes bats-core com mocks
└── .github/workflows/                # CI: ShellCheck + bats tests
```
</details>

---

## Licença

MIT — veja o arquivo [LICENSE](LICENSE).
