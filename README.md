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

Minha lib pessoal para manter o mesmo padrão de desenvolvimento em todos os meus ambientes e equipamentos.

---

Eu trabalho em vários projetos com stacks diferentes — Laravel, Python, Node — e sempre tive o mesmo problema: trocar de máquina ou reinstalar o sistema significava horas reconfigurando editor, plugins, LSPs, ferramentas de terminal. Cada ambiente ficava ligeiramente diferente do anterior. Às vezes algo que funcionava num lugar quebrava em outro.

Criei essa lib para resolver isso de vez.

A ideia é simples: cada stack vive num container Arch Linux isolado, criado com um único comando, com tudo que eu uso no dia a dia já configurado — zsh, oh-my-zsh, AstroNvim com os LSPs certos para a linguagem, Homebrew, fzf, btop. O container compartilha o `$HOME` com o host, então meus arquivos e histórico de shell estão lá naturalmente.

**Não é substituto do Docker.** Docker roda serviços — banco, API, fila. Isso aqui é o ambiente onde eu *programo*. São coisas diferentes.

Se você tem o mesmo problema, sinta-se à vontade para usar e contribuir.

---

### Na prática

**Novo equipamento ou reinstalação do sistema:**
```bash
git clone https://github.com/Luan1Schons/distrobox-my-dev-environment.git
dmde create laravel && dmde install dev-laravel astronvim
# ambiente idêntico ao anterior em minutos
```

**Começar a trabalhar num projeto Laravel:**
```bash
dmde create laravel                  # Arch + PHP + Composer + nvm
dmde install dev-laravel astronvim   # AstroNvim com LSPs de PHP, Blade e TypeScript
dmde enter dev-laravel
```

**Começar a trabalhar num projeto Python:**
```bash
dmde create python                   # Arch + pyenv + poetry
dmde install dev-python astronvim    # AstroNvim com LSP de Python
dmde enter dev-python
```

**Começar a trabalhar num projeto PHP:**
```bash
dmde create php85                    # Arch + PHP 8.5 nativo + Composer
dmde create php83                    # Arch + PHP 8.3 nativo + Composer
dmde create php84                    # Ubuntu 22.04 + PHP 8.4 (ondrej/php) + Composer
dmde create php74                    # Ubuntu 22.04 + PHP 7.4 (ondrej/php) + Composer
dmde create php73                    # Ubuntu 22.04 + PHP 7.3 (ondrej/php) + Composer
dmde install dev-php85 astronvim     # AstroNvim com LSP de PHP (intelephense)
dmde enter dev-php85
```

**Recriar um ambiente do zero:**
```bash
dmde rm dev-laravel     # remove container e limpa todo o tracking
dmde create laravel     # recria limpo
```

---

## Requisitos

- [Distrobox](https://distrobox.it/)
- [Podman](https://podman.io/) ou Docker

---

## CLI — `dmde`

O comando `dmde` é o ponto de entrada unificado para todas as operações. Ele é linkado em `~/.local/bin/dmde` dentro de cada container durante o setup.

```
dmde <comando> [args...]
```

### Comandos de container

| Comando | Descrição |
|---------|-----------|
| `dmde create <stack> [nome]` | Cria um novo container de desenvolvimento |
| `dmde enter <container>` | Entra em um container |
| `dmde rm <container>` | Remove um container e limpa o tracking |
| `dmde list` | Lista todos os containers |
| `dmde status` | Mostra containers gerenciados com stack e extras instalados |

### Comandos de extras

| Comando | Descrição |
|---------|-----------|
| `dmde install <container> <extra> [extra2 ...]` | Instala um ou mais extras no container |
| `dmde uninstall <container> <extra>` | Desinstala um extra do container |
| `dmde extras` | Lista os extras disponíveis e suas dependências |

### Exemplos

```bash
dmde create laravel                      # cria dev-laravel
dmde create laravel meu-projeto          # cria meu-projeto com a stack laravel
dmde enter dev-laravel
dmde list
dmde status
dmde install dev-laravel brew
dmde install dev-laravel astronvim       # instala git + neovim automaticamente
dmde uninstall dev-laravel brew
dmde extras
```

---

## Stacks

Uma stack é um container Linux pré-configurado (Arch ou Ubuntu, dependendo da stack) com um toolchain de linguagem e ambiente de shell.

| Stack | Nome do container | Ferramentas |
|-------|------------------|-------------|
| `laravel` | `dev-laravel` | PHP, Composer, nvm |
| `python` | `dev-python` | pyenv, poetry, pip |
| `php85` | `dev-php85` | PHP 8.5 (Arch nativo), Composer |
| `php83` | `dev-php83` | PHP 8.3 (Arch nativo), Composer |
| `php84` | `dev-php84` | PHP 8.4 (Ubuntu 22.04 + ondrej/php), Composer |
| `php74` | `dev-php74` | PHP 7.4 (Ubuntu 22.04 + ondrej/php), Composer |
| `php73` | `dev-php73` | PHP 7.3 (Ubuntu 22.04 + ondrej/php), Composer |

Todas as stacks compartilham uma base comum: zsh, git, curl, fzf, btop, oh-my-zsh, antigen.

### Criando um container

```bash
dmde create laravel               # → dev-laravel
dmde create laravel meu-projeto   # → meu-projeto (nome customizado, stack laravel)
dmde create python
```

### Versões customizadas

A versão padrão de cada stack pode ser substituída via variável de ambiente no momento da criação. Útil para manter múltiplas versões em paralelo.

**Python** (padrão: 3.12.10):
```bash
PYTHON_VERSION=3.9.21 dmde create python             # Python 3.9 em dev-python
PYTHON_VERSION=3.9.21 dmde create python dev-py39    # Python 3.9 num container separado
```

Para listar todas as versões disponíveis, dentro de um container com a stack instalada:
```bash
pyenv install --list    # versões Python disponíveis
```

### Entrando em um container

```bash
dmde enter dev-laravel
```

### Extensões PHP

Cada stack PHP tem um arquivo `distrobox/<stack>/extensions` com uma extensão por linha. O setup lê esse arquivo e instala tudo automaticamente. Para adicionar ou remover extensões, edite o arquivo e recrie o container.

**Exemplo — adicionar redis ao php83:**
```
# distrobox/php83/extensions
php83-gd
php83-intl
php83-sodium
php83-pgsql
php83-sqlite
php83-redis        # adicione aqui
```

```bash
dmde rm dev-php83
dmde create php83
```

> Stacks Arch (`php83`, `php85`) usam o prefixo `phpXY-` (ex: `php83-redis`).
> Stacks Ubuntu (`php73`, `php74`, `php84`) usam o prefixo `phpX.Y-` (ex: `php8.4-redis`).

---

## Extras

Extras são ferramentas opcionais instaladas no container após a criação. As dependências são resolvidas automaticamente.

| Extra | Depende de | Descrição |
|-------|-----------|-----------|
| `git` | — | Git via pacman |
| `neovim` | — | Neovim via pacman |
| `brew` | `git` | Homebrew para Linux |
| `lazyvim` | `git`, `neovim` | Config inicial do LazyVim |
| `astronvim` | `git`, `neovim` | AstroNvim v4 com isolamento por stack |

### Instalando extras

```bash
dmde install dev-laravel brew
dmde install dev-laravel astronvim       # instala git + neovim primeiro automaticamente
dmde install dev-laravel brew astronvim  # múltiplos extras de uma vez
```

### Shell drop-ins

Extras que modificam o shell (PATH, aliases, variáveis de ambiente) escrevem em `~/.zshrc.d/<nome>.zsh`. Esses arquivos são carregados automaticamente na inicialização. Para desativar a config de shell de um extra, delete o drop-in correspondente.

### AstroNvim — isolamento por stack

O extra `astronvim` usa `NVIM_APPNAME` para dar a cada stack sua própria config do Neovim isolada, mesmo quando os containers compartilham o `$HOME`.

```
~/.config/nvim-laravel/   →  dotfiles/astronvim/base/ + stacks/laravel/
~/.config/nvim-python/    →  dotfiles/astronvim/base/ + stacks/python/
```

O drop-in `~/.zshrc.d/astronvim.zsh` define `NVIM_APPNAME` automaticamente com base na stack do container.

---

## Estrutura do projeto

```
distrobox-my-dev-environment/
├── dmde                        # CLI principal (create, enter, rm, list, install, extras, status, uninstall)
├── create.sh                   # Lógica de criação de containers
├── install.sh                  # Instalador de extras com resolução de dependências
│
├── distrobox/
│   ├── lib/
│   │   ├── base.sh             # Setup base Arch (zsh, oh-my-zsh, dotfiles, link dmde)
│   │   └── base-ubuntu.sh      # Setup base Ubuntu (apt, zsh, oh-my-zsh, dotfiles)
│   ├── laravel/setup.sh        # Stack Laravel (PHP, Composer, nvm)
│   ├── python/setup.sh         # Stack Python (pyenv, poetry)
│   ├── php85/                  # PHP 8.5 (Arch nativo + Composer)
│   │   ├── setup.sh
│   │   ├── extensions          # uma linha por extensão pacman
│   │   └── meta                # DESCRIPTION / BASE para `dmde stacks`
│   ├── php83/                  # PHP 8.3 (Arch nativo + Composer)
│   ├── php84/                  # PHP 8.4 (Ubuntu 22.04 + ondrej/php + Composer)
│   ├── php74/                  # PHP 7.4 (Ubuntu 22.04 + ondrej/php + Composer)
│   └── php73/                  # PHP 7.3 (Ubuntu 22.04 + ondrej/php + Composer)
│
├── extras/
│   ├── core/
│   │   ├── git/install.sh
│   │   ├── neovim/install.sh
│   │   └── brew/install.sh
│   ├── editors/
│   │   ├── astronvim/install.sh    # Isolamento via NVIM_APPNAME
│   │   └── lazyvim/install.sh
│
├── dotfiles/
│   ├── base.zshrc              # Config zsh compartilhada (carrega ~/.zshrc.d/*)
│   ├── laravel/.zshrc
│   ├── python/.zshrc
│   ├── php85/.zshrc
│   ├── php83/.zshrc
│   ├── php84/.zshrc
│   ├── php74/.zshrc
│   ├── php73/.zshrc
│   └── astronvim/
│       ├── base/               # Config Lua compartilhada do AstroNvim
│       └── stacks/
│           ├── laravel/        # Packs PHP, HTML-CSS, TypeScript, Blade
│           ├── python/         # Pack Python
│           ├── php85/          # Pack PHP (intelephense)
│           ├── php83/          # Pack PHP (intelephense)
│           ├── php84/          # Pack PHP (intelephense)
│           ├── php74/          # Pack PHP (intelephense)
│           └── php73/          # Pack PHP (intelephense)
│
└── tests/
    ├── helpers/mock.bash       # Helpers de mock para bats-core
    ├── base.bats
    ├── base-ubuntu.bats
    ├── create.bats
    ├── install.bats
    ├── dmde.bats
    ├── astronvim.bats
    ├── laravel.bats
    ├── php85.bats
    ├── php83.bats
    ├── php84.bats
    ├── php74.bats
    ├── php73.bats
    └── python.bats
```

---

## Como os extras funcionam internamente

O `install.sh` lê o array `DEPENDS=()` de cada `install.sh` de extra e instala as dependências primeiro (recursivamente). Os extras instalados são rastreados em `~/.local/share/dev-env/extras/<container>/` para evitar reinstalação.

A stack do container é armazenada em `~/.local/share/dev-env/containers/<container>/stack` no momento da criação e passada como variável de ambiente `STACK` para os scripts de extras.

Ao remover um container com `dmde rm`, o tracking de extras e os drop-ins de shell são limpos automaticamente.

---

## Adicionando uma nova stack

1. Crie `distrobox/<stack>/setup.sh` — exporte `STACK`, execute `source base.sh` (ou `base-ubuntu.sh` para stacks Ubuntu), instale as ferramentas
2. (Opcional) Crie `distrobox/<stack>/meta` com `DESCRIPTION=` e `BASE=` para aparecer em `dmde stacks`
3. (Opcional p/ stacks PHP) Crie `distrobox/<stack>/extensions` — uma extensão por linha; o setup instala todas
4. Crie `dotfiles/<stack>/.zshrc` — carregue `~/.zshrc_base`, adicione variáveis de ambiente da stack
5. Execute `dmde create <stack>`

## Adicionando um novo extra

1. Crie `extras/<nome>/install.sh` — declare `DEPENDS=()`, implemente a instalação
2. Execute `dmde install <container> <nome>`
