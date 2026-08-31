<div align="center">

  <img src="assets/img/logo-repo.png" alt="dmde Logo" width="280"/>

  <h1>dmde</h1>
  <p><strong>Distrobox-Powered My Dev Environment</strong></p>

  <p>
    Ambientes de desenvolvimento conteinerizados, descartáveis e reproduzíveis.<br/>
    Um comando, uma stack completa, integrada transparentemente com o seu <code>$HOME</code>.
  </p>

  <p>
    <a href="https://github.com/Luan1Schons/dmde/actions/workflows/tests.yml">
      <img src="https://img.shields.io/github/actions/workflow/status/Luan1Schons/dmde/tests.yml?style=flat-square&label=Tests" alt="Tests" />
    </a>
    <a href="LICENSE">
      <img src="https://img.shields.io/badge/License-MIT-blue?style=flat-square" alt="License" />
    </a>
    <img src="https://img.shields.io/badge/Shell-Bash%20%7C%20Zsh-4EAA25?style=flat-square&logo=gnu-bash&logoColor=white" alt="Shell" />
    <img src="https://img.shields.io/badge/Platform-Linux-FCC624?style=flat-square&logo=linux&logoColor=black" alt="Platform" />
    <img src="https://img.shields.io/badge/Runtime-Podman%20%7C%20Docker-blue?style=flat-square&logo=podman&logoColor=white" alt="Runtime" />
    <a href="https://github.com/Luan1Schons/dmde/stargazers">
      <img src="https://img.shields.io/github/stars/Luan1Schons/dmde?style=flat-square" alt="Stars" />
    </a>
  </p>

  <br/>

  <p align="center">
    <img src="assets/demo.gif" alt="dmde Terminal Demo" width="850" />
  </p>

</div>

---

## 💡 O que é o `dmde`?

O **`dmde`** é um orquestrador de ambientes de desenvolvimento sobre o [Distrobox](https://distrobox.it/). Ele cria containers Linux dedicados para cada linguagem ou projeto — com runtime, compiladores, gerenciadores de pacotes, dotfiles, LSPs e editores pré-configurados —, enquanto compartilha o seu diretório `$HOME` de forma transparente.

> ℹ️ **Isto não é Docker para subir serviços de backend (MySQL, Redis).**  
> É o ambiente onde você **trabalha e programa** — seu terminal, ferramentas de CLI e toolchains isolados sem poluir o sistema operacional host.

---

### 🧠 Modelo Mental & Comparativo

```text
┌─────────────────────────────────────────────────────────────┐
│  Seu Linux Host (Arch, Ubuntu, Fedora, Debian...)           │
│                                                             │
│  ~/projetos/          ← Seus arquivos e código-fonte        │
│  ~/.gitconfig         ← Sua identidade Git                  │
│  ~/.ssh/              ← Suas chaves de autenticação         │
│                                                             │
│  ┌─ dev-laravel ────────────────────────────────────────┐   │
│  │ Arch Linux + PHP 8.4 + Composer + Node.js (nvm)      │   │
│  │ Compartilha $HOME → Edite pelo VS Code do host       │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                             │
│  ┌─ dev-python ─────────────────────────────────────────┐   │
│  │ Arch Linux + Python 3.12 (pyenv) + Poetry + Pip      │   │
│  │ Isolamento de pacotes globais → Zero conflitos       │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

| Recurso | `dmde` (Distrobox) | Docker Tradicional | ASDF / NVM / Pyenv | Máquinas Virtuais |
|---|---|---|---|---|
| **Acesso a arquivos** | `$HOME` nativo e direto | Requer volumes explícitos | `$HOME` nativo | Compartilhamento lento |
| **GPU / Áudio / Display** | Transparente e nativo | Requer flags complexas | Nativo | Requer virtualização |
| **Isolamento de SO** | Containerizado por stack | Container por serviço | Sem isolamento de SO | Isolamento pesado |
| **Uso de Memória** | Quase zero (mesmo kernel) | Médio | Zero | Alto (GBs dedicados) |
| **Poluição de libs host** | **100% isolado e limpo** | 100% limpo | Polui bibliotecas C/sistema | 100% limpo |

---

## ✨ Principais Recursos

- ⚡ **Provisionamento em 1 Comando**: Crie ambientes completos prontos para uso em segundos (`dmde create laravel`).
- 📂 **Integração Fluida com o Host**: Acesso direto a `~/projetos`, chaves `~/.ssh/`, configs do `~/.gitconfig` e servidor gráfico Wayland/X11.
- 🧩 **Extras Modulares com Resolução Automática**: Instale `zsh`, `astronvim`, `lazyvim` ou `brew` com resolução recursiva de dependências.
- 🛡️ **Zero Conflito de Versões**: Rode PHP 7.3, PHP 8.4 e Python 3.9 lado a lado sem quebrar os pacotes do seu sistema host.
- 🔄 **Rebuild Declarativo**: Recrie ou redefina qualquer container com `dmde rebuild <container>`.
- 📝 **Logs Timestampados**: Rastreabilidade completa de cada etapa de instalação em `~/.local/share/dev-env/logs/`.

---

## ⚡ Quick Start

### 1. Requisitos

Certifique-se de ter o `distrobox` e o `podman` (ou `docker`) instalados:

```bash
# Arch Linux
sudo pacman -S distrobox podman

# Ubuntu / Debian
sudo apt install distrobox podman

# Fedora
sudo dnf install distrobox podman
```

### 2. Instalação do `dmde`

```bash
# Clone o repositório
git clone https://github.com/Luan1Schons/dmde.git ~/src/dmde

# Link o executável para o seu PATH
ln -s ~/src/dmde/dmde ~/.local/bin/dmde

# Verifique o catálogo de stacks disponíveis
dmde stacks
```

### 3. Criar e Entrar no Primeiro Ambiente

```bash
# 1. Criar container Laravel
dmde create laravel meu-app

# 2. Entrar no container
dmde enter meu-app
```

---

## 📖 Exemplos Práticos de Uso

### 🚀 Exemplo 1: Stack Laravel / PHP 8.4 com Node & Vite
Crie um ambiente para desenvolvimento full-stack em PHP sem instalar nada no host:

```bash
# Cria o container com PHP, Composer e Node.js
dmde create laravel app-ecommerce

# Instala AstroNvim e Zsh no container (opcional)
dmde install app-ecommerce zsh astronvim

# Entra no container e inicia o projeto
dmde enter app-ecommerce
cd ~/projetos/ecommerce
composer install
npm run dev
```

---

### 🐍 Exemplo 2: Data Science & Python com Versões Específicas
Defina a versão exata do Python desejada usando a variável `PYTHON_VERSION`:

```bash
# Cria ambiente travado no Python 3.11.9 com Poetry
PYTHON_VERSION=3.11.9 dmde create python data-pipeline

# Entra no ambiente
dmde enter data-pipeline
cd ~/projetos/pipeline
poetry install
poetry run python main.py
```

---

### 🕰️ Exemplo 3: Manutenção de Sistemas Legados (PHP 7.4 / 7.3)
Execute e depure aplicações antigas sem precisar regredir a versão do PHP do seu sistema principal:

```bash
# Cria ambiente baseado em Ubuntu 22.04 com PHP 7.4 isolado
dmde create php74 legacy-system

# Entra e executa o código legado
dmde enter legacy-system
php -v # PHP 7.4.33
composer install --ignore-platform-reqs
```

---

### ⚡ Exemplo 4: IDE no Terminal (AstroNvim + LazyVim + Homebrew)
Instale ferramentas avançadas de desenvolvimento dentro do container com resolução automática:

```bash
# Instala Neovim, AstroNvim e Homebrew de uma só vez
dmde install dev-laravel astronvim brew

# Ao entrar, o editor já está pronto com LSPs configurados
dmde enter dev-laravel
nvim app/Http/Controllers/HomeController.php
```

---

### 🛠️ Exemplo 5: Customizando Extensões do PHP
Cada stack PHP possui um arquivo de extensões declarativo em `distrobox/<stack>/extensions`. Para adicionar extensões (ex: `redis`, `gd`, `intl`):

```bash
# 1. Edite as extensões da stack
echo "php84-redis" >> distrobox/php84/extensions

# 2. Recrie o container aplicando as novas extensões
dmde rebuild dev-php84
```

---

## 📦 Catálogo de Stacks & Extras

### Stacks Disponíveis

| Stack | Imagem Base | Toolchain Incluído | Cenário Recomendado |
|---|---|---|---|
| `laravel` | Arch Linux | PHP 8.x, Composer, Node.js (`nvm`), fzf, btop | Aplicações full-stack Laravel / Vue / React |
| `python` | Arch Linux | `pyenv`, `poetry`, `pip`, fzf, btop | Projetos Python com versões customizáveis |
| `php85` | Arch Linux | PHP 8.5 nativo, Composer, fzf | Testes com as últimas versões do PHP |
| `php84` | Ubuntu 22.04 | PHP 8.4 (ppa:ondrej), Composer | Projetos corporativos baseados em LTS |
| `php83` | Arch Linux | PHP 8.3 nativo, Composer | Aplicações PHP modernas |
| `php74` | Ubuntu 22.04 | PHP 7.4 (ppa:ondrej), Composer | Manutenção e migração de código legado |
| `php73` | Ubuntu 22.04 | PHP 7.3 (ppa:ondrej), Composer | Manutenção e migração de código legado |

---

### Extras Disponíveis

| Extra | Dependências | Descrição |
|---|---|---|
| `zsh` | — | Zsh + Oh-My-Zsh + Antigen + Powerlevel10k |
| `astronvim` | `git`, `neovim` | IDE AstroNvim v4 com LSP configurado para a stack |
| `lazyvim` | `git`, `neovim` | Configuração starter moderna do LazyVim |
| `brew` | `git` | Homebrew package manager para Linux |
| `neovim` | — | Neovim atualizado |
| `git` | — | Git e ferramentas de versionamento |

---

## 📋 Comandos da CLI (Cheatsheet)

| Comando | Descrição |
|---|---|
| `dmde create <stack> [nome]` | Cria um novo container de desenvolvimento |
| `dmde enter <container>` | Entra no container (`bash -l`) |
| `dmde install <container> <extra...>` | Instala extras adicionais no container |
| `dmde uninstall <container> <extra>` | Remove um extra do container |
| `dmde status` | Exibe resumo de containers ativos, stacks e extras |
| `dmde rebuild <container>` | Recria o container do zero preservando a stack |
| `dmde rm <container>` | Remove o container e limpa todos os rastros |
| `dmde logs <container>` | Exibe logs timestampados do provisionamento |
| `dmde stacks` | Lista todas as stacks disponíveis para criação |
| `dmde extras` | Lista todos os extras modulares disponíveis |

---

## 📚 Documentação Detalhada

Para guias aprofundados sobre arquitetura, tracking interno, criação de novas stacks e personalização, consulte o **[Guia Completo](docs/guide.md)**.

---

## 📄 Licença

Distribuído sob a licença **MIT**. Veja o arquivo **[LICENSE](LICENSE)** para mais detalhes.

Autor: [Luan Schons](https://github.com/Luan1Schons)
