# dmde

<p align="center">
  <img src="assets/img/logo-repo.png" alt="dmde" width="300"/>
</p>

<p align="center">
  <a href="https://github.com/Luan1Schons/dmde/actions/workflows/tests.yml">
    <img src="https://github.com/Luan1Schons/dmde/actions/workflows/tests.yml/badge.svg" alt="Tests"/>
  </a>
  <a href="https://github.com/Luan1Schons/dmde/blob/main/LICENSE">
    <img src="https://img.shields.io/badge/license-MIT-blue.svg" alt="License"/>
  </a>
  <img src="https://img.shields.io/badge/shell-bash%20%2F%20zsh-89E051?logo=gnubash&logoColor=white" alt="Shell"/>
  <img src="https://img.shields.io/badge/platform-Linux-FCC624?logo=linux&logoColor=black" alt="Platform"/>
  <img src="https://img.shields.io/badge/powered%20by-Distrobox-blue?logo=docker&logoColor=white" alt="Distrobox"/>
  <a href="https://github.com/Luan1Schons/dmde/stargazers">
    <img src="https://img.shields.io/github/stars/Luan1Schons/dmde" alt="Stars"/>
  </a>
</p>

<p align="center"><em>Um comando, um ambiente de desenvolvimento completo, idêntico em qualquer máquina Linux.</em></p>

---

## O que é?

Um gerenciador de ambientes de desenvolvimento conteinerizados construído sobre [Distrobox](https://distrobox.it/). Cria containers Linux isolados para cada linguagem — com shell, editor, LSPs e toolchain pré-configurados — compartilhando o `$HOME` do host para acesso transparente aos seus arquivos.

**Problema que resolve:** configurar ferramentas do zero a cada máquina nova custa horas e gera inconsistências. Manter múltiplas versões de PHP, Python ou Node no mesmo sistema causa conflitos constantes.

**Solução:** cada stack vive num container isolado, criado por **um comando**, já pronto para usar.

> Isto não é Docker para serviços. É o ambiente onde você **programa** — terminal, editor, ferramentas de CLI.

---

## Modelo mental

```
┌──────────────────────────────────────────────────┐
│  Seu Linux (host)                                │
│                                                  │
│  ~/projetos/          ← seus arquivos reais      │
│  ~/.gitconfig         ← sua identidade           │
│  ~/.ssh/              ← suas chaves              │
│                                                  │
│  ┌─ dev-laravel ─────────────────────────────┐   │
│  │ Arch Linux + PHP, Composer, nvm, fzf      │   │
│  │ Compartilha $HOME → edita arquivos direto │   │
│  └───────────────────────────────────────────┘   │
│                                                  │
│  ┌─ dev-python ──────────────────────────────┐    │
│  │ Arch Linux + pyenv, poetry, pip, fzf      │   │
│  │ Compartilha $HOME → sem conflitos         │   │
│  └───────────────────────────────────────────┘   │
└──────────────────────────────────────────────────┘
```

**Stack:** define o toolchain de uma linguagem (imagem base, pacotes, dotfiles, extensões).

**Extra:** ferramenta opcional instalada depois (zsh, Neovim, Homebrew). Dependências resolvidas automaticamente.

---

## Requisitos

| Ferramenta | Comando |
|---|---|
| [Distrobox](https://distrobox.it/) | `sudo pacman -S distrobox podman` (Arch) / `sudo apt install distrobox podman` (Debian/Ubuntu) / `sudo dnf install distrobox podman` (Fedora) |
| Podman (recomendado) ou Docker | incluso nos comandos acima |

---

## Quickstart

```bash
git clone https://github.com/Luan1Schons/dmde.git
cd dmde

# Criar o primeiro container
./dmde create laravel

# Entrar no ambiente
dmde enter dev-laravel
```

Após o primeiro `create`, `dmde` fica disponível globalmente em `~/.local/bin/dmde`.

---

## Stacks

| Stack     | Imagem base   | Use caso                                |
|-----------|---------------|-----------------------------------------|
| `laravel` | Arch Linux    | Laravel/PHP com Node.js                 |
| `python`  | Arch Linux    | Python com versão configurável (pyenv)  |
| `php85`   | Arch Linux    | PHP 8.5 isolado                         |
| `php83`   | Arch Linux    | PHP 8.3 isolado                         |
| `php84`   | Ubuntu 22.04  | PHP 8.4 isolado                         |
| `php74`   | Ubuntu 22.04  | Manutenção de sistemas legados          |
| `php73`   | Ubuntu 22.04  | Manutenção de sistemas legados          |

> Nome padrão: `dev-<stack>`. Customizável: `dmde create laravel meu-projeto`.
>
> Python aceita versão: `PYTHON_VERSION=3.9.21 dmde create python`.
>
> → [Guia completo de stacks](docs/guide.md#stacks)

---

## Extras

Ferramentas opcionais instaladas após o container. Dependências resolvidas recursivamente.

| Extra       | Depende de      | Descrição                                     |
|-------------|-----------------|-----------------------------------------------|
| `zsh`       | —               | zsh + oh-my-zsh + antigen + powerlevel10k     |
| `astronvim` | `git`, `neovim` | AstroNvim v4 com config isolada por stack     |
| `lazyvim`   | `git`, `neovim` | LazyVim starter config                        |
| `brew`      | `git`           | Homebrew para Linux                           |
| `git`       | —               | Git                                           |
| `neovim`    | —               | Neovim                                        |

```bash
dmde install dev-laravel zsh astronvim   # múltiplos de uma vez
dmde uninstall dev-laravel brew          # bloqueado se outro extra depender
```

> → [Guia completo de extras](docs/guide.md#extras)

---

## CLI

| Comando                              | O que faz                                     |
|--------------------------------------|-----------------------------------------------|
| `dmde create <stack> [nome]`         | Cria container (default: `dev-<stack>`)       |
| `dmde enter <container>`             | Entra no container (`bash -l`)                |
| `dmde install <container> <extra>`   | Instala extras (resolve dependências)         |
| `dmde status`                        | Containers, stacks e extras instalados        |
| `dmde rebuild <container>`           | Recria do zero com a stack original           |
| `dmde rm <container>`                | Remove container e limpa rastros              |
| `dmde logs <container>`              | Logs timestampados do setup                   |
| `dmde stacks / extras / list / help` | Catálogo, lista e ajuda                       |

> Logs em `~/.local/share/dev-env/logs/<container>.log`.
>
> → [Referência completa da CLI](docs/guide.md#cli-referencia-completa)

---

## Documentação

Tudo que você precisa está no **[guia completo](docs/guide.md)**:

- [Fluxo de trabalho detalhado](docs/guide.md#fluxo-de-trabalho-típico)
- [Stacks: versões, extensões, customização](docs/guide.md#stacks)
- [Extras: drop-ins de shell, AstroNvim](docs/guide.md#extras)
- [CLI: referência completa e logs](docs/guide.md#cli-referencia-completa)
- [Funcionamento interno: tracking, limpeza](docs/guide.md#funcionamento-interno)
- [Customizando: adicionar stacks e extras](docs/guide.md#customizando)
- [Estrutura do projeto](docs/guide.md#estrutura-do-projeto)

---

## Licença

MIT — veja [LICENSE](LICENSE).
